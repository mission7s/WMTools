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

  TWMTimeLine = class(TCustomControl)
  private
    { Private declarations }
    FHeader: TTLHeader;
    FHeaderProperty: TTLHeaderProperty;
    FSplitThread: TTLSplitThread;

    FLineDC: HDC;
    FBrush: TBrush;
    FPrevBrush: HBrush;

    FLineBitmap: TBitmap;

    FRailBrush: TBrush;
    FRailPrevBrush: HBrush;

    FSplitDC: HDC;
    FSplitBitmap: TBitmap;

    FRailBitmap: TBitmap;

    FRectangle: TRect;
    FRectangleDC: HDC;
    FRectangleBrush: TBrush;
    FRectanglePrevBrush: HBrush;
    FCanRectangle: Boolean;
    FIsRectangle: Boolean;

    FDragDC: HDC;
    FDragBrush: TBrush;
    FDragPrevBrush: HBrush;
    FDragBitmap: TBitmap;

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

    FDragTracks: TTLTracks;
    FDragSourceComp: TTLComposition;
    FDragTargetComp: TTLComposition;
    FDragSourcePoint: TPoint;
    FDragging: Boolean;
    FDraggPossible: Boolean;

    FNewAppProc, FOldAppProc: TFarProc;

    FOnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent;
    FOnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnVideoGroupDrawEvent: TTLVideoGroupDrawEvent;
    FOnAudioGroupDrawEvent: TTLAudioGroupDrawEvent;
    FOnScrollEvent: TTLScrollEvent;
    FOnSizeChangedEvent: TNotifyEvent;

    function GetHeaderProperty: TTLHeaderProperty;
    procedure SetHeaderProperty(const Value: TTLHeaderProperty);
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

    procedure CreateVideoCompositions(ACount: Integer);

    procedure CreateAudioCompositions(ACount: Integer);

    procedure UpdateScrollRange;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;

    procedure GradientFillRect(Orient: TGradientOrientation; Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);
    function GetCompositionByPoint(X, Y: Integer): TTLComposition;
    function GetCompositionByTrack(ATrack: TTLTrack): TTLComposition;
    function GetTrackByPoint(X, Y: Integer): TTLTrack;

    procedure DragTrackBegin(X, Y: Integer);
    procedure DraggingTrack(X, Y: Integer);
    procedure DragTrackEnd(X, Y: Integer);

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

    procedure DragOver(Source: TObject; X, Y: Integer; State: TDragState;
      var Accept: Boolean); override;

    property VideoCompositionList: TList read FVideoCompositionList;
    property AudioCompositionList: TList read FAudioCompositionList;
  public
    { Public declarations }
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;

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

    procedure DrawMarkPrev;
    procedure DrawMarkNExt;

    procedure DrawDragPrev;
    procedure DrawDragNext;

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
  published
    { Published declarations }
    property Align;
    property Anchors;
    property ParentFont;
    property TabStop;
    property OnDragOver;
//    property Color;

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

    procedure WMVScroll(var Message: TWMVScroll); message WM_VSCROLL;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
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
  published
    { Published declarations }
  end;

  TTLVideoGroup = class(TTLGroup)
  private
    { Private declarations }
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

    procedure SetInPoint(const Value: Integer);
    procedure SetOutPoint(const Value: Integer);
    procedure SetDuration(const Value: Integer);

    procedure SetFileName(const Value: String);
    procedure SetSelected(const Value: Boolean);
  protected
    function GetComposition: TTLComposition;
    procedure SetIndex(Value: Integer); override;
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

    property Composition: TTLComposition read FComposition;
    property Items[Index: Integer]: TTLTrack read GetTrack write SetTrack; Default;
  end;

  TTLComposition = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FGroup: TTLGroup;
    FIndex: Integer;

    FTracks: TTLTracks;
    FSelectedTrack: TTLTrack;

    FCanvasBitmap: TBitmap;

    function GetTrackByPoint(X, Y: Integer): TTLTrack;

    procedure SetTracks(Value: TTLTracks);
    procedure SetSelectedTrack(Value: TTLTrack);
    procedure SeletedAll(Value: Boolean);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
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
  end;

implementation

uses Types;

procedure TWMTimeLine.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
Canvas.Brush.Color := $00797979;
  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
    FrameRect(Message.DC, R, Canvas.Brush.Handle);
    R := ClientRect;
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

    Message.Result := 1;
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

procedure TWMTimeLine.DragOver(Source: TObject; X, Y: Integer; State: TDragState; var Accept: Boolean);
begin
  inherited DragOver(Source, X, Y, State, Accept);
  GetParentForm(Self).Caption := IntToStr(X) + ': ' + IntToStr(Y);
  Accept := True;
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
  FDragging := False;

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

//  CreateVideoCompositions(FVideoCount);
//  CreateAudioCompositions(FAudioCount);

//  FSplitter := TTLSplitter.Create(Self);

//  FSplitterThread := TTLSplitterThread.Create(Self);
//  FSplitterThread.Resume;
end;

destructor TWMTimeLine.Destroy;
var
  I: Integer;
begin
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
    FVideoCount := Value;
    CreateVideoCompositions(Value);
    VideoGroup.AdjustComposition;
  end;
end;

procedure TWMTimeLine.SetAudioCount(const Value: Integer);
begin
  if Value < 1 then exit;

  if FAudioCount <> Value then
  begin
    FAudioCount := Value;
    CreateAudioCompositions(Value);
    AudioGroup.AdjustComposition;
  end;
end;

procedure TWMTimeLine.CreateVideoCompositions(ACount: Integer);
var
  I: Integer;
  Panel: TTLVideoComposition;
begin
  if ACount <= 0 then exit;

  if FVideoCompositionList.Count < ACount then
  begin
//    ShowMessage(IntToStr(FVideoCompositionList.Count));
//    ShowMessage(IntToStr(ACount));
    for I := FVideoCompositionList.Count to ACount - 1 do
    begin
      Panel := TTLVideoComposition.Create(FVideoGroup, I - 1);
//    ShowMessage('2');
//    ShowMessage('3');
    end;
  end
  else if FVideoCompositionList.Count > ACount then
  begin
    for I := FVideoCompositionList.Count - 1 downto ACount do
    begin
      TTLVideoComposition(FVideoCompositionList[I]).Free;
    end;
  end;
end;

procedure TWMTimeLine.CreateAudioCompositions(ACount: Integer);
var
  I: Integer;
  Panel: TTLAudioComposition;
begin
  if ACount <= 0 then exit;

  if FAudioCompositionList.Count < ACount then
  begin
    for I := FAudioCompositionList.Count to ACount - 1 do
    begin
      Panel := TTLAudioComposition.Create(FAudioGroup, I - 1);
//      FAudioCompositionList.Add(Panel);
    end;
  end
  else if FAudioCompositionList.Count > ACount then
  begin
    for I := FAudioCompositionList.Count - 1 downto ACount do
    begin
      TTLAudioComposition(FAudioCompositionList[I]).Free;
//      FAudioCompositionList.Delete(I);
    end;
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
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
  Canvas.Brush.Color := $00797979;
//  Canvas.FrameRect(R);

  R := ClientRect;
//  InflateRect(R, -1, -1);
  R.Bottom := FHeaderProperty.HeaderHeight;
  R.Left := FHeader.Width;
  Canvas.Brush.Color := $00797979;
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
  R.Top := FVideoGroup.Top + FVideoGroup.Height;
  R.Bottom := FAudioGroup.Top;
  Canvas.Brush.Color := $00797979;//$0097A3A5;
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
// Reapint, Invalidate ∏µŒ ªÁøÎ«ÿæﬂ ≤˜±Ëæ¯¥¬ Ω∫≈©∑— √≥∏Æ µ 
    Self.Repaint;
    Self.Invalidate;
//---
      Dec(FRectangle.Left, NewPos - FXScrollPos);
    FXScrollPos := NewPos;
      GetParentForm(Self).Caption := IntToStr(Rectangle.Left);
//    DrawRailNExt;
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
  FVideoGroup.Width := Msg.Width;// - GetSystemMetrics(SM_CXVSCROLL);
  FAudioGroup.Width := Msg.Width;// - GetSystemMetrics(SM_CXVSCROLL);

  FVideoGroup.Height := (Msg.Height - FHeaderProperty.HeaderHeight - GetSystemMetrics(SM_CYHSCROLL) - 2) div 2;
  FAudioGroup.Height := Msg.Height - FHeaderProperty.HeaderHeight - FVideoGroup.Height - 2;// - + GetSystemMetrics(SM_CXHSCROLL);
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
// ø©±‚ø°º≠ ∫∏ø©¡÷∞Ì ΩÕ¿∫ ƒ¡∆Æ∑—¿« ø™ø™¿∫ ≈ı∏Ì«— øµø™ø°º≠ ¡¶ø‹∏¶ «—¥Ÿ.
// æ∆∑°¿« ƒ⁄µÂ¥¬ ∆˚ø° πˆ∆∞¿Ã «œ≥™ ¿÷¥Ÿ¥¬ º≥¡§«œø° ƒ⁄µ˘«— ∞Õ¿”.
// ∫∏ø©¡÷∞Ì ΩÕ¿∫ ƒ¡∆Æ∑—¿« øµø™¿∫ æ∆∑°¿« ƒ⁄µÂ∏¶ ¬¸∞Ì«ÿº≠ ∏µŒ ¡¶∞≈«ÿ ¡÷æÓæﬂ«‘.
{X := X + FHeaderProperty.RailImage.Width div 2;
Y := Y; }
{ButtonRgn := CreateRectRgn(0, 0, Width, FHeaderProperty.RailImage.Height);
CombineRgn(FullRgn, FullRgn, ButtonRgn, RGN_OR);

ButtonRgn := CreateRectRgn(FHeaderProperty.RailImage.Height, FHeaderProperty.RailImage.Width div 2 - 1, FHeaderProperty.RailImage.Width div 2 - 1, Height);
CombineRgn(FullRgn, FullRgn, ButtonRgn, RGN_OR);
//*******************************************************************************

// ªı∑ŒøÓ ¿©µµ øµø™¿ª º≥¡§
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
    FDragBrush.Style := bsClear;
    FDragBrush.Color := clGray;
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
end;

procedure TWMTimeLine.DrawLineNext;
var
  P: TPoint;
begin
  if FLineDC = 0 then exit;
  if FLineBitmap = nil then exit;

    P.Y := 0;
    P.X := FSplit;// else
  FLineBitmap.Width := 1;
  FLineBitmap.Height := FHeaderProperty.HeaderHeight;
  BitBlt(FLineBitmap.Canvas.HAndle,0, 0, FLineBitmap.Width, FLineBitmap.Height, Header.Canvas.Handle, P.X, P.Y, SRCCOPY);
  with P do PatBlt(FLineDC, X, Y, 1, FHeaderProperty.HeaderHeight, PATCOPY);
end;

procedure TWMTimeLine.DrawRailPrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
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
end;

procedure TWMTimeLine.DrawRailNext;
var
  P: TPoint;
  X, iPos: Integer;
  MaskDC: HDC;
  Save: THandle;
begin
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
  BitBlt(FSplitBitmap.Canvas.Handle,0, 0, 1, Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), Canvas.Handle, P.X, P.Y, SRCCOPY);
//  MoveToEx(FSplitDC, P.X, P.Y, @P);
//  LineTo(FSplitDC, P.X, P.Y + Height);
  with P do PatBlt(FSplitDC, X, Y, 1, Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);
//  BitBlt(FSplitDC, P.X, P.Y, 1, Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATINVERT);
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
  with P do PatBlt(FSplitDC, X, Y, 1, Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);
//  BitBlt(FSplitDC, P.X, P.Y, 1, Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATINVERT);
end;

procedure TWMTimeLine.DrawRectangle;
var
  R: TRect;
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

    if Top < HeaderProperty.HeaderHeight then
      Top := HeaderProperty.HeaderHeight;
    if Bottom > ClientHeight - GetSystemMetrics(SM_CYHSCROLL) then
      Bottom := ClientHeight - GetSystemMetrics(SM_CYHSCROLL);
    if Right >= ClientWidth - GetSystemMetrics(SM_CXVSCROLL) then
      Right := ClientWidth - GetSystemMetrics(SM_CXVSCROLL);
    if Left <= 0 then
      Left := 0;

    if Top = Bottom then exit;
    if Left = Right then exit;
    PatBlt(FRectangleDC, Left + 1, Top, Right - Left - 1, 1, PATINVERT);
    PatBlt(FRectangleDC, Right - 1, Top + 1, 1, Bottom - Top - 1, PATINVERT);
    PatBlt(FRectangleDC, Left, Bottom - 1, Right - Left - 1, 1, PATINVERT);
    PatBlt(FRectangleDC, Left, Top, 1, Bottom - Top - 1, PATINVERT);
  end;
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

procedure TWMTimeLine.DrawDragPrev;
begin
  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;

  with FDragBitmap do
  begin
    BitBlt(FDragDC, 0, 0, Width, Height, Canvas.Handle, 0, 0, SRCCOPY);
  end;
end;

procedure TWMTimeLine.DrawDragNext;
var
  R, T: TRect;
  I: Integer;
  Track: TTLTrack;
  ACanvas: TCanvas;
  Comp: TTLComposition;
begin
  if FDragDC = 0 then exit;
  if FDragBitmap = nil then exit;

  ACanvas := TCanvas.Create;
  try
    ACanvas.Handle := FDragDC;
    with FDragBitmap do
    begin
      Width   := ClientWidth;
      Height  := ClientHeight;
      BitBlt(Canvas.Handle, 0, 0, Width, Height, Self.Canvas.Handle, 0, 0, SRCCOPY);
    end;

    for I := 0 to FDragTracks.Count - 1 do
    begin
      Track := FDragTracks[I];

      if ((Track.TrackType = ttVideo) and (FDragTargetComp is TTLVideoComposition)) or
         ((Track.TrackType = ttAudio) and (FDragTargetComp is TTLAudioComposition)) then
      begin
        R := FDragTargetComp.ClientRect;
        R.TopLeft := FDragTargetComp.ClientToScreen(R.TopLeft);
        R.BottomRight := FDragTargetComp.ClientToScreen(R.BottomRight);

        R.TopLeft := ScreenToClient(R.TopLeft);
        R.BottomRight := ScreenToClient(R.BottomRight);

        InflateRect(R, -1, -1);
        R.Left  := GetXPosFromFrameNumber(Track.InPoint);
        R.Right := GetXPosFromFrameNumber(Track.OutPoint);
      end
      else
      begin
        Comp := GetCompositionByTrack(Track);
        if Comp = nil then Continue;

        R := Comp.ClientRect;
        R.TopLeft := Comp.ClientToScreen(R.TopLeft);
        R.BottomRight := Comp.ClientToScreen(R.BottomRight);

        R.TopLeft := ScreenToClient(R.TopLeft);
        R.BottomRight := ScreenToClient(R.BottomRight);

        InflateRect(R, -1, -1);
        R.Left  := GetXPosFromFrameNumber(Track.InPoint);
        R.Right := GetXPosFromFrameNumber(Track.OutPoint);
      end;

      // Track Fill Rect
      if Track.Selected then
      begin
        ACanvas.Brush.Color := clGray;
        ACanvas.FillRect(R);
      end
      else
      begin
        ACanvas.Brush.Color := $00D3D7BD;
        ACanvas.FillRect(R);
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

      // ø¯∫ª∞˙ In¿Ã µø¿œ«“ ∞ÊøÏ «•Ω√
      if Track.InPoint = Track.OrgInPoint then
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

      // ø¯∫ª∞˙ Out¿Ã µø¿œ«“ ∞ÊøÏ «•Ω√
      if Track.OutPoint = Track.OrgOutPoint then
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

      // Clip Name
      T := R;
      InflateRect(T, -1, -1);
      T.Bottom := T.Top + 15;
      ACanvas.Font := Font;
      if Track.Selected then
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
      ACanvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(Track.FileName));
    end;
  finally
    ACanvas.Free;
  end;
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
//  if X <= 0 then Result := 0
//  else
    with FAudioGroup, FHeaderProperty do
    begin
      Result := Trunc((X + FXScrollPos - 1) / (FrameGap / FrameSkip));
      if (Result < 1) then Result := 0;
    end;
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
//  if F <= 0 then Result := 0
//  else
    with FAudioGroup, FHeaderProperty do
    begin
      Result := Trunc(F * (FrameGap / FrameSkip)) - FXScrollPos + 1;
//      if {(F >= FFrameCount) and} (Result >= (ClientWidth - 1)) then Result := ClientWidth - 1;
//      if {(F >= FFrameCount) and} (Result >= (ClientWidth - 1)) then
//        if (F >= FFrameCount) then Result := ClientWidth - 1
//        else if FRailImage.Graphic <> nil then Result := -FRailImage.Width
//        else Result := ClientWidth + GetSystemMetrics(SM_CXVSCROLL) - 1;
//        else Result := ClientWidth + GetSystemMetrics(SM_CXVSCROLL) + FRailImage.Width - 1;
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

function TWMTimeLine.GetCompositionByPoint(X, Y: Integer): TTLComposition;
var
  I: Integer;
  R: TRect;
  Track: TTLTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    R := VideoCompositions[I].ClientRect;
    R.TopLeft := VideoCompositions[I].ClientToScreen(R.TopLeft);
    R.BottomRight := VideoCompositions[I].ClientToScreen(R.BottomRight);

    R.TopLeft := ScreenToClient(R.TopLeft);
    R.BottomRight := ScreenToClient(R.BottomRight);

    if PtInRect(R, Point(X, Y)) then
    begin
      Result := VideoCompositions[I];
      exit;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
  begin
    R := AudioCompositions[I].ClientRect;
    R.TopLeft := AudioCompositions[I].ClientToScreen(R.TopLeft);
    R.BottomRight := AudioCompositions[I].ClientToScreen(R.BottomRight);

    R.TopLeft := ScreenToClient(R.TopLeft);
    R.BottomRight := ScreenToClient(R.BottomRight);

    if PtInRect(R, Point(X, Y)) then
    begin
      Result := AudioCompositions[I];
      exit;
    end;
  end;
end;

function TWMTimeLine.GetCompositionByTrack(ATrack: TTLTrack): TTLComposition;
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

function TWMTimeLine.GetTrackByPoint(X, Y: Integer): TTLTrack;
var
  I, J: Integer;
  R: TRect;
  Track: TTLTrack;
begin
  Result := nil;

  for I := 0 to VideoCompositionList.Count - 1 do
  begin
    R := VideoCompositions[I].ClientRect;
    R.TopLeft := VideoCompositions[I].ClientToScreen(R.TopLeft);
    R.BottomRight := VideoCompositions[I].ClientToScreen(R.BottomRight);

    R.TopLeft := ScreenToClient(R.TopLeft);
    R.BottomRight := ScreenToClient(R.BottomRight);

    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];

      R.Left  := GetXPosFromFrameNumber(Track.InPoint);
      R.Right := GetXPosFromFrameNumber(Track.OutPoint);
      if InRange(X, R.Left, R.Right) and InRange(Y, R.Top, R.Bottom) then
      begin
        Result := Track;
        exit;
      end;
    end;
  end;

  for I := 0 to AudioCompositionList.Count - 1 do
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

procedure TWMTimeLine.DragTrackBegin(X, Y: Integer);
var
  I, J: Integer;
  Track, DragTrack: TTLTrack;
begin
  FDragSourceComp := GetCompositionByPoint(X, Y);
  FDragTracks := TTLTracks.Create(nil, TTLTrack);

  for I := 0 to VideoCompositionList.Count - 1 do
    for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
    begin
      Track := VideoCompositions[I].Tracks[J];
      if Track.Selected then
      begin
        DragTrack := TTLTrack.Create(FDragTracks);
        DragTrack.Assign(Track);
      end;
    end;

  for I := 0 to AudioCompositionList.Count - 1 do
    for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
    begin
      Track := AudioCompositions[I].Tracks[J];
      if Track.Selected then
      begin
        DragTrack := TTLTrack.Create(FDragTracks);
        DragTrack.Assign(Track);
      end;
    end;

  if FDragTracks.Count <= 0 then exit;

  BeginDrag(False);
end;.DraggingTrack(X, Y: Integer);
var
  I, XSub: Integer;
  Track: TTLTrack;
  SaveIn, SaveOut: Integer;
begin
  FDraggPossible := False;
  if not FDragging then exit;

  FDragTargetComp := GetCompositionByPoint(X, Y);
  if FDragTargetComp = nil then
  begin
    Screen.Cursor := crNoDrop;
    exit;
  end;

  if ((FDragSourceComp is TTLVideoComposition) and (FDragTargetComp is TTLAudioComposition)) or
     ((FDragSourceComp is TTLAudioComposition) and (FDragTargetComp is TTLVideoComposition)) then
  begin
    Screen.Cursor := crNoDrop;
    exit;
  end;

  FDraggPossible := True;
  XSub := GetFrameNumberFromXPos(X) - GetFrameNumberFromXPos(FDragSourcePoint.X);

  DrawDragPrev;
  for I := 0 to FDragTracks.Count - 1 do
  begin
    Track := FDragTracks[I];
    if ((Track.TrackType = ttVideo) and (FDragTargetComp is TTLVideoComposition)) or
       ((Track.TrackType = ttAudio) and (FDragTargetComp is TTLAudioComposition)) then
    begin
      SaveIn  := Track.InPoint;
      SaveOut := Track.OutPoint;

      Track.InPoint   := Track.InPoint + XSub;
      Track.OutPoint  := Track.OutPoint + XSub;
    end;
  end;
  DrawDragNext;
  FDragSourcePoint := Point(X, Y);
end;

procedure TWMTimeLine.DragTrackEnd(X, Y: Integer);
var
  Composition: TTLComposition;
begin
  FDragging := False;

  FDragTracks.Free;

  if not FDraggPossible then exit;
  FDraggPossible := False;
{

  Composition := GetCompositionByPoint(X, Y);
  if Composition = nil then
  begin
    Screen.Cursor := crNoDrop;
    exit;
  end; }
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
begin
  inherited MouseDown(Button, Shift, X, Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
  if Button = mbLeft then
  begin
    SetFocus;
    SplitPos := GetXPosFromFrameNumber(FrameNumber);

    GetCursorPos(P);
    P := FAudioGroup.ScreenToClient(P);
;eNumber(FrameNumber);n  °
      ¢
        GetCursorPos(P);P' £
        P := FAudioGroup.ScreenToClient(P);Client(P ;);Client(P););););););););););Client(P);););););););););Client(P);reenToClient(P);););ToClient(P);nt(P);Group.ScreenToClient(P);Client(P);p.ScreenToClient(P););););omFrameNumber(FrameNumber);n  A
      B
        GetCursorPos(P);P' C
        P := FAudioGroup.ScreenToClient(P);Client(P);.Memo1.Lines.Add('MouseDown'); h
      if Button = mbLeft then i
      begin j
        SetFocus;4 k
        SplitPos := GetXPosFromFrameNumber(FrameNumber);n  l
      m
        GetCursorPos(P);P' n
        P := FAudioGroup.ScreenToClient(P);Client(P);                                                                                                                                                                                                                                                                                                                         e e
        if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then4 f
    //    if InRange(X, SplitPos - 5, SplitPos + 5) thena	 g
        begin h
          FInSplitter := True;o  i
      j
          DrawLinePrev; k
          DrawRailPrev;0 l
          FFrameNumber := GetFrameNumberFromXPos(X);t& m
          {if FIsSplit then }DrawRailNext;o  n
      o
   {      FControl.DrawRailPrev;A p
         FControl.FrameNumber := FControl.GetFrameNumberFromXPos(X); q
     //    Paint;. r
          FControl.DrawRailNext; }F s
        end t
        elseo	 u
        begin v
          // Track select checkingF+ w
          NewSelected := GetTrackByPoint(X, Y);  x
          if NewSelected <> nil theno y
          begin& z
            if not (ssShift in Shift) then, {
            begin! |
              TrackSeletedAll(False);? }
              NewSelected.Composition.SelectedTrack := NewSelected; ~
            end 
            elsew Ä
            begin& Å
              if NewSelected.Selected thenc Ç
              begin* É
                NewSelected.Selected := False;T Ñ
              endD Ö
              else NewSelected.Composition.SelectedTrack := NewSelected;  Ü
            end;s á
            FCanRectangle := False;	 à
          end
 â
          elsea ä
          begin ã
            TrackSeletedAll(False); å
            FCanRectangle := True;;
 é
          end;a é
   {      // Video track% è
         for I := 0 to VideoCount - 1 do ê
         beginB ë
           NewSelected := VideoCompositions[I].GetTrackByPoint(X, Y);d" í
           if NewSelected <> nil theni ì
           begin( î
             if not (ssShift in Shift) then[ ï
             begin6 ñ
               VideoCompositions[I].SelectedTrack := nil;P> ó
               VideoCompositions[I].SelectedTrack := NewSelected;  ò
             end ô
             elsed ö
             begin( õ
               if NewSelected.Selected thend ú
               begin, ù
                 NewSelected.Selected := False;c û
               endC ü
               else VideoCompositions[I].SelectedTrack := NewSelected; †
             end;s °
           end ¢
           elsed £
           begin< §
             VideoCompositions[I].SelectedTrack := NewSelected;l •
           end;d ¶
          end; }d ß
        end;d  ®
       ©
      ™
    //    FInSplitter := True;s ´
    //  AllocateLineDC; ¨
    //      DrawLine; ≠
      end;  Æ
    end;d  Ø
     C ∞
    procedure TWMTimeLine.MouseMove(Shift: TShiftState; X, Y: Integer); ±
    var ≤
      NewSplit: Integer;e ≥
      NewSize, Split: Integer;e ¥
      SplitPos: Integer;t µ
      P: TPoint;I ∂
      I, J, V: Integer; ∑
      R, T: TRect;e ∏
      Track: TTLTrack;; π
    begin# ∫
      inherited MouseMove(Shift, X, Y);I ª
    //              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseMove');G º
    //  GetParentForm(Self).Caption := IntToStr(GetFrameNumberFromXPos(X));! Ω
    //    if not FIsSplit then  exit;- æ
    //  if csLoading in ComponentState then exit;  ø
       ¿
      ¡
      if FInSplitter then ¬
      begin √
        if (ssLeft in Shift) then	 ƒ
        begin8 ≈
          if InRange(X, 1, FAudioGroup.ClientWidth - 1) thene ∆
          begin& «
            if FIsSplit then DrawRailPrev;e2 »
            FFrameNumber := GetFrameNumberFromXPos(X);)& …
            if FIsSplit then DrawRailNext;F  
            FIsSplit := True;  À
     d Ã
            if Assigned(FOnFrameNumberChangedEvent) then FOnFrameNumberChangedEvent(Self, FFrameNumber);n Õ
     {      DrawRailPrev;n1 Œ
           FrameNumber := GetFrameNumberFromXPos(X);6 œ
     //      if (FrameNumber <= 1) then FrameNumber := 1;O –
     //      RePaint;eE —
     //      GetParentForm(Self).Caption := Format('%d', [FrameNumber]); “
            DrawRailNext;   }
 ”
          end;a ‘
        end ’
        elsed	 ÷
        begin ◊
          DrawLineNext; ÿ
          FInSplitter := False; Ÿ
        end;n ⁄
      end €
      elsed ‹
      begin ›
        if (ssLeft in Shift) then	 ﬁ
        begin ﬂ
          if FCanRectangle then ‡
          begin ·
            if IsRectangle then ‚
            begin „
              DrawRectangle;hA ‰
              Rectangle := Rect(Rectangle.Left, Rectangle.Top, X, Y); Â
            end Ê
            elsec Á
            begin Ë
              FIsRectangle := True;( È
              Rectangle := Rect(X, Y, X, Y);f# Í
              Screen.Cursor := crCross; Î
            end;r  Ï
      Ì
            DrawRectangle;r  Ó
      Ô
            // Checking selectedr 
            R := Rectangle;  Ò
            if R.Right < R.Left thens Ú
            begin Û
              V := R.Left;. Ù
              R.Left := R.Right;t ı
              R.Right := V; ˆ
            end;R  ˜
       ¯
            if R.Bottom < R.Top thens ˘
            begin ˙
              V := R.Top; ˚
              R.Top := R.Bottom;t ¸
              R.Bottom := V;t ˝
            end;B  ˛
     7 ˇ
            for I := 0 to VideoCompositionList.Count - 1 do              begin/               T := VideoCompositions[I].ClientRect;F               T.TopLeft := VideoCompositions[I].ClientToScreen(T.TopLeft);nN               T.BottomRight := VideoCompositions[I].ClientToScreen(T.BottomRight);t       1               T.TopLeft := ScreenToClient(T.TopLeft);9               T.BottomRight := ScreenToClient(T.BottomRight);       @               for J := 0 to VideoCompositions[I].Tracks.Count - 1 do. 	              begin4 
                Track := VideoCompositions[I].Tracks[J];C       =                 T.Left  := GetXPosFromFrameNumber(Track.InPoint);>                 T.Right := GetXPosFromFrameNumber(Track.OutPoint);d•                 if ((InRange(R.Top, T.Top, T.Bottom) or InRange(R.Bottom, T.Top, T.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) orß                                                                                                  InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) or•                    ((InRange(T.Top, R.Top, R.Bottom) or InRange(T.Bottom, R.Top, R.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) ort, T.Right) or.Right) ororororor                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                           © P                                                                                                 InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) then Q                begin% R                  Track.Selected := True; S                end) T                else Track.Selected := False; U              end;s V            end;d  W     7 X            for I := 0 to AudioCompositionList.Count - 1 do Y            begin/ Z              T := AudioCompositions[I].ClientRect;F [              T.TopLeft := AudioCompositions[I].ClientToScreen(T.TopLeft); N \              T.BottomRight := AudioCompositions[I].ClientToScreen(T.BottomRight);   ]     1 ^              T.TopLeft := ScreenToClient(T.TopLeft);9 _              T.BottomRight := ScreenToClient(T.BottomRight);  `     @ a              for J := 0 to AudioCompositions[I].Tracks.Count - 1 do. b              begin4 c                Track := AudioCompositions[I].Tracks[J];C  d     = e                T.Left  := GetXPosFromFrameNumber(Track.InPoint);> f                T.Right := GetXPosFromFrameNumber(Track.OutPoint);d• g                if ((InRange(R.Top, T.Top, T.Bottom) or InRange(R.Bottom, T.Top, T.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) orß h                                                                                                 InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) or• i                   ((InRange(T.Top, R.Top, R.Bottom) or InRange(T.Bottom, R.Top, R.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or© j                                                                                                 InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) then k                begin% l                  Track.Selected := True; m                end) n                else Track.Selected := False; o              end;s p            end;d  q     8 r     {      for I := 0 to AudioCompositionList.Count - 1 do  s           begin/ t             R := AudioCompositions[I].ClientRect;F u             R.TopLeft := AudioCompositions[I].ClientToScreen(R.TopLeft); N v             R.BottomRight := AudioCompositions[I].ClientToScreen(R.BottomRight);   w    1 x             R.TopLeft := ScreenToClient(R.TopLeft);9 y             R.BottomRight := ScreenToClient(R.BottomRight);  z    @ {             for J := 0 to AudioCompositions[I].Tracks.Count - 1 do. |             begin4 }               Track := AudioCompositions[I].Tracks[J];C  ~    =                R.Left  := GetXPosFromFrameNumber(Track.InPoint);> Ä               R.Right := GetXPosFromFrameNumber(Track.OutPoint);dO Å               if InRange(X, R.Left, R.Right) and InRange(Y, R.Top, R.Bottom) then Ç               begin É                 Result := Track;f Ñ                 exit; Ö               end;i Ü             end;d á           end;d  à      â      ä     ã           // Videoi' å           for I := 0 to VideoCount - 1 do@ ç             for J := 0 to VideoCompositions[I].Tracks.Count - 1 do  é             begin8 è     //          VideoCompositions[I].SelectedTrack := nil;t6 ê               VTrack  := VideoCompositions[I].Tracks[J];l> ë               InXPos  := GetXPosFromFrameNumber(VTrack.InPoint);d? í               OutXPos := GetXPosFromFrameNumber(VTrack.OutPoint);ü ì               if ((InRange(VideoCompositions[I].Top, R.Top, R.Bottom)) or (InRange(VideoCompositions[I].Top + VideoCompositions[I].Height, R.Top, R.Bottom))) and_ î                  ((InRange(InXPos, R.Left, R.Right)) or (InRange(OutXPos, R.Left, R.Right))) then: ï                 VideoCompositions[I].SelectedTrack := VTracka* ñ               else VTrack.Selected := False;d ó             end;s
 ò         end;e ô        end;       } 	 ö          end
 õ          else  ú          beginE ù            if not FDragging then BeginDrag(False);//DragTrackBegin(X, Y) û    //        else  ü    //        DraggingTrack(X, Y); 
 †          end;s °        end ¢        elsed	 £        begin6 §          SplitPos := GetXPosFromFrameNumber(FrameNumber);r  •      ¶          GetCursorPos(P);P) ß          P := FAudioGroup.ScreenToClient(P);g ®          if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then! ©            Screen.Cursor := crHSplit& ™          else Screen.Cursor := crDefault;l ´        end;s ¨      end;d  ≠      Æ      NewSplit := X;n Ø    //  DrawLine; ∞    //  if FSplit <> NewSplit thenD ±      if FIsDrawComplete then ≤      begin) ≥        if not FInSplitter then DrawLinePrev; ¥        FSplit := NewSplit; µ      //  DrawLine;) ∂        if not FInSplitter then DrawLineNext; ∑      end;   ∏     % π      if FInSplitter or FIsRectangle then ∫      beginT ª        if Assigned(FSplitThread) and (FSplitThread.Suspended) then FSplitThread.Resume;  º    //    if X > ClientWidth then- Ω    //      Perform(WM_HSCROLL, SB_LINERIGHT, 0);0 æ          //SendMessage(Handle, SB_LINERIGHT, 0, 0);S ø      end ¿      else/ ¡      beginY ¬        if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend; √      end;   ƒ      ≈      exit;  ∆       «     / »      if not FInSplitter and (ssLeft in Shift) then …      begin          GetCursorPos(P);  À        P := ScreenToClient(P); Ã        if FIsRectangle thenP	 Õ        begin Œ          DrawRectangle;tD œ          FRectangle := Rect(FRectangle.Left, FRectangle.Top, P.X, P.Y);F –        end —        elsee	 “        begin ”          FIsRectangle := True;- ‘          FRectangle := Rect(P.X, P.Y, P.X, P.Y); ’        end;e  ÷      ◊        DrawRectangle;= ÿ      end;a  Ÿ     / ⁄      if FInSplitter and not (ssLeft in Shift) then €      begin ‹        DrawLineNext; ›        FInSplitter := False; ﬁ      end;n  ﬂ     + ‡      if FInSplitter and (ssLeft in Shift) then ·      begin4 ‚      if InRange(X, 1, FAudioGroup.ClientWidth - 1) then. „      begin$ ‰          if FIsSplit then DrawRailPrev;t0 Â          FFrameNumber := GetFrameNumberFromXPos(X);t$ Ê          if FIsSplit then DrawRailNext;F Á          FIsSplit := True;  Ë     0 È        if Assigned(FOnFrameNumberChangedEvent) thent	 Í        begin5 Î          FOnFrameNumberChangedEvent(Self, FFrameNumber); Ï        end;n Ì   {      DrawRailPrev;C/ Ó         FrameNumber := GetFrameNumberFromXPos(X);4 Ô   //      if (FrameNumber <= 1) then FrameNumber := 1;;    //      RePaint;eC Ò   //      GetParentForm(Self).Caption := Format('%d', [FrameNumber]); Ú          DrawRailNext;   } Û      end;D Ù      end ı      elseD ˆ      begin2 ˜      SplitPos := GetXPosFromFrameNumber(FrameNumber);,  ¯      ˘      GetCursorPos(P);P% ˙      P := FAudioGroup.ScreenToClient(P);Client(P);                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               c Ô      if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then         Screen.Cursor := crHSplit" Ò      else Screen.Cursor := crDefault;l Ú      end;   Û      Ù      NewSplit := X;r ı    //  DrawLine; ˆ    //  if FSplit <> NewSplit thenu ˜      if FIsDrawComplete then ¯      begin' ˘      if not FInSplitter then DrawLinePrev; ˙      FSplit := x;l ˚    //  DrawLine;' ¸      if not FInSplitter then DrawLineNext; ˝      end;o  ˛     % ˇ      if FInSplitter or FIsRectangle then        beginT         if Assigned(FSplitThread) and (FSplitThread.Suspended) then FSplitThread.Resume;i     //    if X > ClientWidth then-     //      Perform(WM_HSCROLL, SB_LINERIGHT, 0);0           //SendMessage(Handle, SB_LINERIGHT, 0, 0);S       end       else/       beginY         if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend; 	      end;  
    end;d       G     procedure TWMTimeLine.MouseUp(Button: TMouseButton; Shift: TShiftState;       X, Y: Integer);     begin)       inherited MouseUp(Button, Shift, X, Y);              if Button = mbLeft then       begin         if FIsRectangle thenn	         begin           DrawRectangle;t           FIsRectangle := False;S         end;s                if FInSplitter then	         begin           DrawLineNext;           FInSplitter := False;         end;n           {    if FDragging then 	         begin !         DragTrackEnd(X, Y); "         FDragging := False;
 #        end; }   $     Y %        if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend; &      end;  '      Screen.Cursor := crDefault; (    end;r  )      *    { TTLHeaderProperty}r  +     = ,    constructor TTLHeaderProperty.Create(ATimeLine: TWMTimeLine); -    begin .      FTimeLine := ATimeLine;  /      0      FHeaderHeight     := 32;r 1      FFrameCount := 180000;2  2      FFrameRate  := FrameRate29_97;e 3      FFrameStep  := 15;m 4      FFrameGap   := 7; 5      FFrameSkip  := 30;m  6      7      FBarGap   := 14;0 8      FBarLarge := 20;0 9      FBarSmall := 10;0 :      FBarColor := clGray;R  ;      <      FColor    := clSilver;t  =       >      FRailImage := TPicture.Create;e ?    end;a  @     % A    destructor TTLHeaderProperty.Destroy; B    begin C      FRailImage.Free;e D      inherited;. E    end;h  F     8 G    procedure TTLHeaderProperty.Assign(Source: TPersistent);i H    var& I      TLHeaderProperty: TTLHeaderProperty;r J    begin% K      if Source is TTLHeaderProperty then L      begin2 M        TLHeaderProperty := TTLHeaderProperty(Source);t2 N        HeaderHeight := TLHeaderProperty.HeaderHeight;t. O        FrameCount := TLHeaderProperty.FrameCount;g, P        FrameRate := TLHeaderProperty.FrameRate;t, Q        FrameStep := TLHeaderProperty.FrameStep;t* R        FrameGap := TLHeaderProperty.FrameGap;p, S        FrameSkip := TLHeaderProperty.FrameSkip;t& T        BarGap := TLHeaderProperty.BarGap;e* U        BarLarge := TLHeaderProperty.BarLarge;p* V        BarSmall := TLHeaderProperty.BarSmall;p* W        BarColor := TLHeaderProperty.BarColor;p$ X        Color := TLHeaderProperty.Color;C1 Y        RailImage.Assign(TLHeaderProperty.RailImage); Z      end  [      else inherited Assign(Source);p \    end;s  ]     < ^    procedure TTLHeaderProperty.SetHeaderHeight(Value: Integer);; _    begin  `      if FHeaderHeight <> Value thene a      begin b        FHeaderHeight := Value;] c        with FTimeLine do Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight)); d      end;t e    end;d  f     : g    procedure TTLHeaderProperty.SetFrameCount(Value: Integer);L h    begin i      if FFrameCount <> Value thent j      begin k    //    FControl.DrawPrev;e l        FFrameCount := Value;  m        FTimeLine.UpdateScrollRange;r n    //    FControl.Header.DrawTime;* o    //    FControl.VideoCompositions[0].Paint;V) p       //FControl.AudioCompositions[0].Paint; q    //    FControl.DrawNext;s r        FTimeLine.Invalidate; s      end;i t    end;d  u     8 v    procedure TTLHeaderProperty.SetFrameRate(Value: Double);) w    begin x      if FFrameRate <> Value then y      begin z    //    FControl.DrawPrev;  {        FFrameRate := Value;   |        FTimeLine.UpdateScrollRange;r }    //    FControl.Header.DrawTime;* ~    //    FControl.VideoCompositions[0].Paint;a)        //FControl.AudioCompositions[0].Paint; Ä    //    FControl.DrawNext;s Å        FTimeLine.Invalidate; Ç      end;i É    end;d  Ñ     9 Ö    procedure TTLHeaderProperty.SetFrameStep(Value: Integer); Ü    begin á      if FFrameStep  <> Value thent à      begin â    //    FControl.DrawPrev;e ä        FFrameStep  := Value;  ã        FTimeLine.UpdateScrollRange;r å    //    FControl.Header.DrawTime;* ç    //    FControl.VideoCompositions[0].Paint;a) é       //FControl.AudioCompositions[0].Paint; è    //    FControl.DrawNext;s ê        FTimeLine.Invalidate; ë      end;i í    end;d  ì     8 î    procedure TTLHeaderProperty.SetFrameGap(Value: Integer);; ï    begin ñ      if FFrameGap  <> Value then ó      begin ò    //    FControl.DrawPrev;  ô        FFrameGap  := Value;   ö        FTimeLine.UpdateScrollRange;r õ    //    FControl.Header.DrawTime;* ú    //    FControl.VideoCompositions[0].Paint;l) ù       //FControl.AudioCompositions[0].Paint; û    //    FControl.DrawNext;s ü        FTimeLine.Invalidate; †      end;i °    end;d  ¢     9 £    procedure TTLHeaderProperty.SetFrameSkip(Value: Integer); §    begin •      if FFrameSkip  <> Value thent ¶      begin ß    //    FControl.DrawPrev;e ®        FFrameSkip  := Value;  ©        FTimeLine.UpdateScrollRange;r ™    //    FControl.Header.DrawTime;* ´    //    FControl.VideoCompositions[0].Paint;a) ¨       //FControl.AudioCompositions[0].Paint; ≠    //    FControl.DrawNext;s Æ        FTimeLine.Invalidate; Ø      end;i ∞    end;d  ±     6 ≤    procedure TTLHeaderProperty.SetBarGap(Value: Integer);r ≥    begin ¥      if FBarGap  <> Value then µ      begin ∂    //    FControl.DrawPrev;h ∑        FBarGap  := Value;v ∏    //    FControl.Header.DrawTime; π    //    FControl.DrawNext;a ∫        FTimeLine.Invalidate; ª      end;i º    end;d  Ω     8 æ    procedure TTLHeaderProperty.SetBarLarge(Value: Integer);; ø    begin ¿      if FBarLarge  <> Value then ¡      begin ¬    //    FControl.DrawPrev;  √        FBarLarge  := Value;  ƒ    //    FControl.Header.DrawTime; ≈    //    FControl.DrawNext;a ∆        FTimeLine.Invalidate; «      end;i »    end;d  …     8      procedure TTLHeaderProperty.SetBarSmall(Value: Integer);; À    begin Ã      if FBarSmall  <> Value then Õ      begin Œ    //    FControl.DrawPrev;  œ        FBarSmall  := Value;  –    //    FControl.Header.DrawTime; —    //    FControl.DrawNext;a “        FTimeLine.Invalidate; ”      end;i ‘    end;d  ’     7 ÷    procedure TTLHeaderProperty.SetBarColor(Value: TColor); ◊    begin ÿ      if FBarColor <> Value thenS Ÿ      begin ⁄    //    FControl.DrawPrev;t €        FBarColor := Value; ‹    //    FControl.Header.DrawTime; ›    //    FControl.DrawNext;a ﬁ        FTimeLine.Invalidate; ﬂ      end;i ‡    end;d  ·       Ø       Ø                                                                                                                                                                                                                                                                                                                                                                                                                        4       procedure TTLHeaderProperty.SetColor(Value: TColor);r       begin         if FColor <> Value then         begin           FColor := Value;            FTimeLine.Invalidate;         end;i       end;d         :       procedure TTLHeaderProperty.SetRailImage(Value: TPicture);L       begin       //  DrawPrev;         FRailImage.Assign(Value);       //  FControl.Header.DrawTime;       //  DrawNext;         FTimeLine.Invalidate;       end;i                { TTLHeader }         <       procedure TTLHeader.CreateParams(var Params: TCreateParams);a       begin!         inherited CreateParams(Params);         with Params dot         beginP       //    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);i         end;W:       //  Params.ExStyle := Params.ExStyle or WS_EX_TRANSPARENT;R       end;          5       constructor TTLHeader.Create(ATimeLine: TWMTimeLine);       begin         inherited Create(ATimeLine);T=      {  TControlStyle = set of (csAcceptsControls, csCaptureMouse,I          csDesignInteractive, csClickEvents, csFramed, csSetCaption, csOpaque,C          csDoubleClicks, csFixedWidth, csFixedHeight, csNoDesignVisible,C          csReplicatable, csNoStdEvents, csDisplayDragImage, csReflector,L           csActionClient, csMenuEvents, csNeedsBorderPaint, csParentBackground); }A                  ,         ControlStyle := ControlStyle + [csOpaque];d         FTimeLine := ATimeLine;         Parent := ATimeLine;n-       //  Height := AControl.HeaderProperty.Height;       //  Align := alTop;       //  inherited Create(AOwner);       //  FControl := AControl;                //  ControlStyle := [csOpaque];         4       //  ControlStyle := ControlStyle + [csNoStdEvents	];,       //  DoubleBuffered := True;       end;D                destructor TTLHeader.Destroy;       begin         inherited Destroy;.       end;h                procedure TTLHeader.DrawTime;       var         I: Integer;'         iLine, iStep, iPos, iLength: Integer;         TC: String;         P: TPoint;;   

F: Integer;                  R: TRect;         Bitmap, B: TBitmap;          BlendFunction: TBlendFuncti n;n       begin         i herited;i                //  FXScrollPos                  Bitmap := TBitmap.Create;B         Bitmap.Width := ClientWidth;// - GetSystemMetrics(SM_CXVSCROLL);g          Bitmap.Height := ClientHeight; *         with FTimeLine.HeaderProperty, Bitmap doe         begin         R := ClientRect;e7         R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);8         R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);X"         Canvas.Brush.Color := $00797979;M         Canvas.FrameRect(R);=                  R := ClientRect;(         R.Bottom := HeaderHeight;9         R.Right := R.Right;// - GetSystemMetrics(SM_CXVSCROLL);         InflateRect(R, -1, -1);            Canvas.Brush.Color := Color;t           Canvas.FillRect(R);g           FTimeLine.GradientFillRect(grVertical, Canvas, Rect(R.Left, R.Top, R.Right, 10), Color, $00C3C3C3);               {  FControl.FMarkIn := 0;        FControl.FMarkOut := 100;9        L := FControl.GetXPosFromFrameNumber(FControl.FMarkIn);        if L < 0 then L := 0;>        W := FControl.GetXPosFromFrameNumber(FControl.FMarkOut) - L;,	        T := 0;         H := ClientHeight; }s         &       //    Canvas.Brush.Color := $00BBAEA9;(&       //  Canvas.FillRect(Rect(L, T, W, H));(         !           Canvas.Pen.Color := BarColor;         "           Canvas.Font := FTimeLine.Font;H                    iPos := 1;t-           I := FTimeLine.GetFrameNumberFromXPos(1);         =       //    FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;D       //    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);p                  &           while (iPos <= ClientWidth - 1) doF&         //  for I := 0 to FFrameCount - 1 doF	           beginü             iPos := Trunc(I * (FrameGap / FrameSkip)) - FTimeLine.FAudioGroup.FXScrollPos + 1;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FXScrollPos + 1;K             if {(I = FrameCount) or} (((I div FrameSkip) mod FrameStep) = 0) then             begin0               TC := FrameToTimeCode(I + 1, FrameRate);p         6               SetBkMode(Canvas.Handle, Windows.TransParent); 1       //        SetBkColor(Canvas.Handle, TransParent);E               Canvas.TextOut(iPos - Canvas.TextWidth(TC) div 2 + 1, 2, TC);$               Canvas.MoveTo(iPos, BarGap);./               Canvas.LineTo(iPos, BarGap + BarLarge);	             end
             elsen             begin:               Canvas.MoveTo(iPos, BarGap + BarLarge - BarSmall); /               Canvas.LineTo(iPos, BarGap + BarLarge);
             end;n             Inc(I, FrameSkip);o           end;c                //    iPos := 0;mD       //    iPos := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);;c       //    Canvas.Draw(iPos - (FRailImage.Width div 2), Height - FRailImage.Height, FRailImage.Graphic);‹       //    StretchBlt(FControl.FSplitDC, iPos - (FRailImage.Height div 2), Height - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);          InflateRect(R, 1, 1);$           Canvas.Brush.Color := $00797979;i         Canvas.FrameRect(R);                   1         if FTimeLine.FMarkIn <> FTimeLine.FMarkOut then         begin;         L := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FMarkIn);         if L < 0 then L := 0;@         W := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FMarkOut) - L;vo       //  if W > ClientWidth - GetSystemMetrics(SM_CXHSCROLL) then W := ClientWidth - GetSystemMetrics(SM_CXHSCROLL);	         T := 0;-         H := FTimeLine.HeaderProperty.HeaderHeight;                  if (W > 0) and (H > 0) then         begin                           B := TBitmap.Create;0         B.Width := W;         B.Height := H;r!         B.Canvas.Brush.Color := clNavy;&         B.Canvas.FillRect(Rect(0, 0, W, H));H                 with BlendFunction do                 begin           BlendOp := AC_SRC_OVER;           BlendFlags := 0;C           AlphaFormat := AC_SRC_OVER;!       //    SourceConstantAlpha := $3A;           SourceConstantAlpha := 25;3                          end;tK       //  BitBlt(Bitmap, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCINVERT);/                 Alphablend(Canvas.Handle, L, T, W, H,N                            B.Canvas.Handle, 0, 0, B.Width, B.Height, BlendFunction);-	         B.Free;         Canvas.Pen.Color := clBlack;H         if L > 0 then         begin           Canvas.MoveTo(L, T);B           Canvas.LineTo(L, T + H);k         end;n!         if L + W < ClientWidth - 1 then         begin           Canvas.MoveTo(L + W, T);             Canvas.LineTo(L + W, T + H);n         end;n         end;n/       //  Canvas.FrameRect(Rect(L, T, L + W, T + H));       //  FMarkCanvas.R       //  AlphaBlend()R5       //  with P do PatBlt(FMarkDC, L, T, W, H, PATINVERT);J       //  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCCOPY);o                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     M       //  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, NOTSRCCOPY);       end;B         end;t                  Canvas.Draw(0, 0, Bitmap);          Bitmap.Free;0                  R := ClientRect;,         R.Left := R.Left + 1;D         R.Top := FTimeLine.FVideoGroup.Top + FTimeLine.FVideoGroup.Height;S(         R.Bottom := FTimeLine.FAudioGroup.Top;T.         Canvas.Brush.Color := $00797979;//$0097A3A5;n         Canvas.FillRect(R);       end;n                procedure TTLHeader.DrawRail;       var         P: TPoint;L         A: Integer;         MaskDC: HDC;e         Save: THandle;d       beginp       //              TForm1(GetParentForm(Self)).Memo1.Lines.Add(Format('Paint Frame : %d', [FControl.FrameNumber]));t                        {    P.Y := 0; "          P.X := FControl.FSplit;// elser"        if not FControl.FIsDrawRail thenr        begin"        FControl.FLineBitmap.Width := 1;rG        FControl.FLineBitmap.Height := FControl.FHeaderProperty.HeaderHeight;ñ        BitBlt(FControl.FLineBitmap.Canvas.HAndle,0, 0, FControl.FLineBitmap.Width, FControl.FLineBitmap.Height, FControl.Canvas.Handle, P.X, P.Y, SRCCOPY);a        end;la         with P do PatBlt(FControl.FLineDC, X, Y, 1, FControl.FHeaderProperty.HeaderHeight, PATCOPY);  }         2           P.Y := FTimeLine.FHeaderProperty.HeaderHeight;tC           P.X := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FrameNumber);       //    P.Y := Top + 2;#         with FTimeLine.FHeaderProperty do         begin#         if not FTimeLine.FIsDrawRail then         begin2         FTimeLine.FRailBitmap.Width := FRailImage.Width;i4         FTimeLine.FRailBitmap.Height := FRailImage.Height;e≥         BitBlt(FTimeLine.FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, FTimeLine.Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, SRCCOPY);         $         FTimeLine.FSplitBitmap.Width := 1;s:         FTimeLine.FSplitBitmap.Height := FTimeLine.Height - P.Y;aí         BitBlt(FTimeLine.FSplitBitmap.Canvas.Handle,0, 0, 1, FTimeLine.Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), Canvas.Handle, P.X, P.Y, SRCCOPY);.B         {if FControl.FIsClickActive then }FTimeLine.FisDrawRail := True;e         end;F         Save := 0;o         MaskDC := 0;.         try$           MaskDC := CreateCompatibleDC(0);F?           Save := SelectObject(MaskDC, FRailImage.Bitmap.MaskHandle);Ê           TransparentStretchBlt(FTimeLine.FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, MaskDC, 0, 0); J      {          TransparentStretchBlt(ACanvas.FHandle, Left, Top, Right - Left,2<            Bottom - Top, Canvas.FHandle, 0, 0, FDIB.dsbm.bmWidth, *             FDIB.dsbm.bmHeight, MaskDC, 0, 0); }F	         finally1           if Save <> 0 then SelectObject(MaskDC, Save);)           if MaskDC <> 0 then DeleteDC(MaskDC);         end;          ¨       //  BitBlt(FControl.FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);          r         with P do PatBlt(FTimeLine.FSplitDC, X, Y, 1, FTimeLine.Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);e         end;        end;d                procedure TTLHeader.Paint;n       var         I: Integer;'         iLine, iStep, iPos, iLength: Integer;         TC: String;         P: TPoint;;         F, NewSplit: Integer;         R: TRect;                begin-       //    GetParentForm(Self).Caption := 'Paint';         inherited;eE       //              TForm1(GetParentForm(Self)).Memo1.Lines.Add('Paint');       //  FControl.FIsSplit := False;                //  FXScrollPos                  DrawTime;t7       if FTimeLine.FIsRectangle then FTimeLine.DrawRectangle;      {      R := Canvas.ClipRect;e?        P.X := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);U        if InRange(P.X - FControl.HeaderProperty.RailImage.width div 2, R.Left, R.Right) orW           InRange(P.X + FControl.HeaderProperty.RailImage.width div 2, R.Left, R.Right) then	          begin$            FControl.FIsDrawRail := False;o          end(           else FControl.FIsDrawRail := True; }t             DrawRail;                        {  GetCursorPos(P);        P := ScreenToClient(P);        P        if InRange(P.Y, ClientRect.Top, FControl.HeaderProperty.HeaderHeight - 1) thent        begin#          with FControl.HeaderProperty do	          beginX            NewSplit := FControl.GetXPosFromFrameNumber(FControl.GetFrameNumberFromXPos(P.X));s          end;w        end        else NewSplit := P.X;        '      //  if FControl.FSplit <> NewSplit then        begin!            if FControl.FSplit > 0 then              FControl.DrawLinePrev;h        FControl.FSplit := NewSplit;h            FControl.DrawLineNext;t         end; }o$       //            FControl.DrawLineNext;h$         FTimeLine.FIsDrawComplete := True;h                   exit;         2      {    P.Y := FControl.FHeaderProperty.HeaderHei
    if InRange(P.X, 1, FAudioGroup.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
//    if InRange(X, SplitPos - 5, SplitPos + 5) then
    begin
      FInSplitter := True;

      DrawLinePrev;
      DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
      {if FIsSplit then }DrawRailNext;

{      FControl.DrawRailPrev;
      FControl.FrameNumber := FControl.GetFrameNumberFromXPos(X);
  //    Paint;
      FControl.DrawRailNext; }
    end
    else
    begin
      // Track select checking
      NewSelected := GetTrackByPoint(X, Y);
      if NewSelected <> nil then
      begin
        if not (ssShift in Shift) then
        begin
          TrackSeletedAll(False);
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
      end
      else
      begin
        TrackSeletedAll(False);
        FCanRectangle := True;
      end;
{      // Video track
      for I := 0 to VideoCount - 1 do
      begin
        NewSelected := VideoCompositions[I].GetTrackByPoint(X, Y);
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
var
  NewSplit: Integer;
  NewSize, Split: Integer;
  SplitPos: Integer;
  P: TPoint;
  I, J, V: Integer;
  R, T: TRect;
  Track: TTLTrack;
begin
  inherited MouseMove(Shift, X, Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseMove');
//  GetParentForm(Self).Caption := IntToStr(GetFrameNumberFromXPos(X));
//    if not FIsSplit then  exit;
//  if csLoading in ComponentState then exit;


  if FInSplitter then
  begin
    if (ssLeft in Shift) then
    begin
      if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
      begin
        if FIsSplit then DrawRailPrev;
        FFrameNumber := GetFrameNumberFromXPos(X);
        if FIsSplit then DrawRailNext;
        FIsSplit := True;

        if Assigned(FOnFrameNumberChangedEvent) then FOnFrameNumberChangedEvent(Self, FFrameNumber);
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
          T := VideoCompositions[I].ClientRect;
          T.TopLeft := VideoCompositions[I].ClientToScreen(T.TopLeft);
          T.BottomRight := VideoCompositions[I].ClientToScreen(T.BottomRight);

          T.TopLeft := ScreenToClient(T.TopLeft);
          T.BottomRight := ScreenToClient(T.BottomRight);

          for J := 0 to VideoCompositions[I].Tracks.Count - 1 do
          begin
            Track := VideoCompositions[I].Tracks[J];

            T.Left  := GetXPosFromFrameNumber(Track.InPoint);
            T.Right := GetXPosFromFrameNumber(Track.OutPoint);
            if ((InRange(R.Top, T.Top, T.Bottom) or InRange(R.Bottom, T.Top, T.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) or
               ((InRange(T.Top, R.Top, R.Bottom) or InRange(T.Bottom, R.Top, R.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) then
            begin
              Track.Selected := True;
            end
            else Track.Selected := False;
          end;
        end;

        for I := 0 to AudioCompositionList.Count - 1 do
        begin
          T := AudioCompositions[I].ClientRect;
          T.TopLeft := AudioCompositions[I].ClientToScreen(T.TopLeft);
          T.BottomRight := AudioCompositions[I].ClientToScreen(T.BottomRight);

          T.TopLeft := ScreenToClient(T.TopLeft);
          T.BottomRight := ScreenToClient(T.BottomRight);

          for J := 0 to AudioCompositions[I].Tracks.Count - 1 do
          begin
            Track := AudioCompositions[I].Tracks[J];

            T.Left  := GetXPosFromFrameNumber(Track.InPoint);
            T.Right := GetXPosFromFrameNumber(Track.OutPoint);
            if ((InRange(R.Top, T.Top, T.Bottom) or InRange(R.Bottom, T.Top, T.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) or
               ((InRange(T.Top, R.Top, R.Bottom) or InRange(T.Bottom, R.Top, R.Bottom)) and (InRange(R.Left, T.Left, T.Right) or InRange(R.Right, T.Left, T.Right) or
                                                                                             InRange(T.Left, R.Left, R.Right) or InRange(T.Right, R.Left, R.Right))) then
            begin
              Track.Selected := True;
            end
            else Track.Selected := False;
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
        if not FDragging then BeginDrag(False);//DragTrackBegin(X, Y)
//        else
//        DraggingTrack(X, Y);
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
  end;

  NewSplit := X;
//  DrawLine;
//  if FSplit <> NewSplit then
  if FIsDrawComplete then
  begin
    if not FInSplitter then DrawLinePrev;
    FSplit := NewSplit;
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
      FIsRectangle := False;
    end;

    if FInSplitter then
    begin
      DrawLineNext;
      FInSplitter := False;
    end;

{    if FDragging then
    begin
      DragTrackEnd(X, Y);
      FDragging := False;
    end; }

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
    with FTimeLine do Perform(WM_SIZE, SIZE_RESTORED, MakeLParam(ClientWidth, ClientHeight));
  end;
end;

procedure TTLHeaderProperty.SetFrameCount(Value: Integer);
begin
  if FFrameCount <> Value then
  begin
//    FControl.DrawPrev;
    FFrameCount := Value;
    FTimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    FTimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameRate(Value: Double);
begin
  if FFrameRate <> Value then
  begin
//    FControl.DrawPrev;
    FFrameRate := Value;
    FTimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    FTimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameStep(Value: Integer);
begin
  if FFrameStep  <> Value then
  begin
//    FControl.DrawPrev;
    FFrameStep  := Value;
    FTimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    FTimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameGap(Value: Integer);
begin
  if FFrameGap  <> Value then
  begin
//    FControl.DrawPrev;
    FFrameGap  := Value;
    FTimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    FTimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameSkip(Value: Integer);
begin
  if FFrameSkip  <> Value then
  begin
//    FControl.DrawPrev;
    FFrameSkip  := Value;
    FTimeLine.UpdateScrollRange;
//    FControl.Header.DrawTime;
//    FControl.VideoCompositions[0].Paint;
   //FControl.AudioCompositions[0].Paint;
//    FControl.DrawNext;
    FTimeLine.Invalidate;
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
    FTimeLine.Invalidate;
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
    FTimeLine.Invalidate;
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
    FTimeLine.Invalidate;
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
    FTimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    FTimeLine.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetRailImage(Value: TPicture);
begin
//  DrawPrev;
  FRailImage.Assign(Value);
//  FControl.Header.DrawTime;
//  DrawNext;
  FTimeLine.Invalidate;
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
  BlendFunction: TBlendFuncti n;
begin
  i herited;

//  FXScrollPos

  Bitmap := TBitmap.Create;
  Bitmap.Width := ClientWidth;// - GetSystemMetrics(SM_CXVSCROLL);
  Bitmap.Height := ClientHeight;
  with FTimeLine.HeaderProperty, Bitmap do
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
    FTimeLine.GradientFillRect(grVertical, Canvas, Rect(R.Left, R.Top, R.Right, 10), Color, $00C3C3C3);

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

    Canvas.Font := FTimeLine.Font;

    iPos := 1;
    I := FTimeLine.GetFrameNumberFromXPos(1);

//    FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;
//    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);


    while (iPos <= ClientWidth - 1) do
  //  for I := 0 to FFrameCount - 1 do
    begin
      iPos := Trunc(I * (FrameGap / FrameSkip)) - FTimeLine.FAudioGroup.FXScrollPos + 1;//// (I / FrameSkip) * FrameGap - FControl.FAudioGroup.FXScrollPos + 1;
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


  if FTimeLine.FMarkIn <> FTimeLine.FMarkOut then
  begin
  L := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FMarkIn);
  if L < 0 then L := 0;
  W := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FMarkOut) - L;
//  if W > ClientWidth - GetSystemMetrics(SM_CXHSCROLL) then W := ClientWidth - GetSystemMetrics(SM_CXHSCROLL);
  T := 0;
  H := FTimeLine.HeaderProperty.HeaderHeight;

  if (W > 0) and (H > 0) then
  begin


  B := TBitmap.Create;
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
  B.Free;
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
//  Canvas.FrameRect(Rect(L, T, L + W, T + H));
//  FMarkCanvas.
//  AlphaBlend()
//  with P do PatBlt(FMarkDC, L, T, W, H, PATINVERT);
//  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  BitBlt(FMarkDC, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, NOTSRCCOPY);
end;
  end;

  Canvas.Draw(0, 0, Bitmap);
  Bitmap.Free;

  R := ClientRect;
  R.Left := R.Left + 1;
  R.Top := FTimeLine.FVideoGroup.Top + FTimeLine.FVideoGroup.Height;
  R.Bottom := FTimeLine.FAudioGroup.Top;
  Canvas.Brush.Color := $00797979;//$0097A3A5;
  Canvas.FillRect(R);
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

    P.Y := FTimeLine.FHeaderProperty.HeaderHeight;
    P.X := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FrameNumber);
//    P.Y := Top + 2;
  with FTimeLine.FHeaderProperty do
  begin
  if not FTimeLine.FIsDrawRail then
  begin
  FTimeLine.FRailBitmap.Width := FRailImage.Width;
  FTimeLine.FRailBitmap.Height := FRailImage.Height;
  BitBlt(FTimeLine.FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, FTimeLine.Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, SRCCOPY);

  FTimeLine.FSplitBitmap.Width := 1;
  FTimeLine.FSplitBitmap.Height := FTimeLine.Height - P.Y;
  BitBlt(FTimeLine.FSplitBitmap.Canvas.Handle,0, 0, 1, FTimeLine.Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), Canvas.Handle, P.X, P.Y, SRCCOPY);
  {if FControl.FIsClickActive then }FTimeLine.FisDrawRail := True;
  end;
  Save := 0;
  MaskDC := 0;
  try
    MaskDC := CreateCompatibleDC(0);
    Save := SelectObject(MaskDC, FRailImage.Bitmap.MaskHandle);
    TransparentStretchBlt(FTimeLine.FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, MaskDC, 0, 0);
{          TransparentStretchBlt(ACanvas.FHandle, Left, Top, Right - Left,
      Bottom - Top, Canvas.FHandle, 0, 0, FDIB.dsbm.bmWidth,
      FDIB.dsbm.bmHeight, MaskDC, 0, 0); }
  finally
    if Save <> 0 then SelectObject(MaskDC, Save);
    if MaskDC <> 0 then DeleteDC(MaskDC);
  end;

//  BitBlt(FControl.FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);

  with P do PatBlt(FTimeLine.FSplitDC, X, Y, 1, FTimeLine.Height - P.Y - GetSystemMetrics(SM_CYHSCROLL), PATCOPY);
  end;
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
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('Paint');
//  FControl.FIsSplit := False;

//  FXScrollPos
           DrawTime;
if FTimeLine.FIsRectangle then FTimeLine.DrawRectangle;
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
  FTimeLine.FIsDrawComplete := True;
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
  P.X := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FrameNumber);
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
  P.X := FTimeLine.GetXPosFromFrameNumber(FTimeLine.MarkIn);
  P.Y := FTimeLine.GetXPosFromFrameNumber(FTimeLine.MarkOut);
//  GetParentForm(Self).Caption := Format('%d, %d, %d, %d', [R.Left, R.Top, R.Right, R.Bottom]);
  if InRange(P.X, R.Left, R.Right) or
     InRange(P.Y, R.Left, R.Right) then
  begin
{    if (R.Left <> ClientRect.Left) or
       (R.Top <> ClientRect.Top) or
       (R.Right <> ClientRect.Right) or
       (R.Bottom <> ClientRect.Bottom) then }
    begin
      FTimeLine.DrawMarkPrev;
    end;
  FTimeLine.DrawMarkNext;
  end;


  begin
    if not FTimeLine.FInSplitter then
    begin
      R := Canvas.ClipRect;
  GetCursorPos(P);
  P := ScreenToClient(P);

  if InRange(P.Y, ClientRect.Top, ClientRect.Bottom) then
  begin
    with FTimeLine.HeaderProperty do
    begin
      NewSplit := FTimeLine.GetXPosFromFrameNumber(FTimeLine.GetFrameNumberFromXPos(P.X));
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
      FTimeLine.DrawLinePrev;
    end;
//  FControl.FrameNumber := FControl.GetFrameNumberFromXPos(P.X);
  FTimeLine.FSplit := NewSplit;
      FTimeLine.DrawLineNext;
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
  if not InRange(P.X, 1, FTimeLine.FAudioGroup.ClientWidth - 1) and (Screen.Cursor = crHSplit) then Screen.Cursor := CrDefault;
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
    FTimeLine.FInSplitter := True;

    FTimeLine.DrawLinePrev;
    {if FControl.FIsSplit then }FTimeLine.DrawRailPrev;
    FTimeLine.FFrameNumber := FTimeLine.GetFrameNumberFromXPos(X);
    if Assigned(FTimeLine.FOnFrameNumberChangedEvent) then
    begin
      FTimeLine.FOnFrameNumberChangedEvent(FTimeLine, FTimeLine.FFrameNumber);
    end;

//              TForm1(GetParentForm(Self)).Memo1.Lines.Add(Format('MouseDown Frame : %d', [FControl.FrameNumber]));
//    Paint;
{    if FControl.FIsSplit then }FTimeLine.DrawRailNext;
//    FControl.DrawLine;
//  AllocateLineDC;
//      DrawLine;
  end;
end;

procedure TTLHeader.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewSplit: Integer;
  F: Integer;
begin
  inherited MouseMove(Shift, X, Y);
//    if not FControl.FIsSplit then  exit;
  with FTimeLine do
  begin
  if FInSplitter and not (ssLeft in Shift) then
  begin
    DrawLineNext;
    FInSplitter := False;
  end;

    if (ssLeft in Shift) and FInSplitter then
    begin
  if InRange(X, 1, FAudioGroup.ClientWidth - 1) then
  begin
//              GetParentForm(Self).Caption := 'Move';
    if Assigned(FSplitThread) then FSplitThread.Resume;
      if FTimeLine.FIsSplit then FTimeLine.DrawRailPrev;
      FTimeLine.FFrameNumber := FTimeLine.GetFrameNumberFromXPos(X);
//      RePaint;
      if FTimeLine.FIsSplit then FTimeLine.DrawRailNext;
    FTimeLine.FIsSplit := True;

    if Assigned(FTimeLine.FOnFrameNumberChangedEvent) then
    begin
      FTimeLine.FOnFrameNumberChangedEvent(FTimeLine, FTimeLine.FFrameNumber);
    end;

      NewSplit := GetXPosFromFrameNumber(GetFrameNumberFromXPos(X));
    FSplit := NewSplit;
  end{
  else ShowMessage('1')};
    end
    else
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
     DrawLineNext;
     end;
//    DrawLine;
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
    if FTimeLine.FInSplitter then FTimeLine.DrawLineNext;
//    UpdateControlSize;
//    StopSizing;
//    ReleaseLineDC;
    FTimeLine.FInSplitter := False;
    if Assigned(FTimeLine.FSplitThread) then FTimeLine.FSplitThread.Suspend;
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
    R.Top := FTimeLine.FVideoGroup.Top + FTimeLine.FVideoGroup.Height;
    R.Bottom := FTimeLine.FAudioGroup.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    Message.Result := 1;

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
begin
  inherited;
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(ClientRect);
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
  TimeLine.Inva idate;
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
begin
  Message.Result := 1;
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

procedure TTLVideoGroup.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TTLVideoComposition;
begin
  inherited;
  R := ClientRect;
  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $0097A3A5;
  for I := TimeLine.VideoCompositionList.Count - 1 downto 0 do
  begin
    Panel := TimeLine.VideoCompositionList[I];
    R.Bottom := Panel.Top + 1;
    Canvas.FillRect(R);

    R.Top := Panel.Top + Panel.Height - 1;
  end;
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
    PanelTop := ClientHeight - VScrollPos
  else PanelTop := TimeLine.GetVideoSubHeight - VScrollPos;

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
  R := ClientRect;
  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $0097A3A5;
  for I := TimeLine.AudioCompositionList.Count - 1 downto 0 do
  begin
    Panel := TimeLine.AudioCompositionList[I];
    R.Top := Panel.Top + Panel.Height;
    Canvas.FillRect(R);

    R.Bottom := Panel.Top + 1;
  end;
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
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TTLTrack.SetInPoint(const Value: Integer);
begin
  if FInPoint <> Value then
  begin
    FInPoint := Value;
    Changed(False);
  end;
end;

procedure TTLTrack.SetOutPoint(const Value: Integer);
begin
  if FOutPoint <> Value then
  begin
    FOutPoint := Value;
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
  if Composition is TTLVideoComposition then Result.TrackType := ttVideo
  else if Composition is TTLAudioComposition then Result.TrackType := ttAudio;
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

function TTLComposition.GetTrackByPoint(X, Y: Integer): TTLTrack;
var
  I, InXPos, OutXPos: Integer;
  Track: TTLTrack;
begin
  Result := nil;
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
  end;
end;

procedure TTLComposition.DrawMark(ACanvas: TCanvas);
var
  L, T, W, H: Integer;
  Bitmap, Blend: TBitmap;
  BlendFunction: TBlendFunction;
begin
  if TimeLine.MarkIn = TimeLine.MarkOut then exit;

  L := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkIn);
  if L < 0 then L := 0;

  W := TimeLine.GetXPosFromFrameNumber(TimeLine.MarkOut) - L;
  T := 0;
  H := ClientHeight - 1;

  if (W <= 0) or (H <= 0) then exit;

  Bitmap := TBitmap.Create;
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
  end;

  // Top, Bottom Line √≥∏Æ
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
  R := Rect(0, 0, ClientWidth, ClientHeight);
  InflateRect(R, -1, -1);
  R.Left  := TimeLine.GetXPosFromFrameNumber(ATrack.InPoint);
  R.Right := TimeLine.GetXPosFromFrameNumber(ATrack.OutPoint);

  // Track Fill Rect
  if ATrack.Selected then
  begin
    ACanvas.Brush.Color := clGray;
    ACanvas.FillRect(R);
  end
  else
  begin
    ACanvas.Brush.Color := $00D3D7BD;
    ACanvas.FillRect(R);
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

  // ø¯∫ª∞˙ In¿Ã µø¿œ«“ ∞ÊøÏ «•Ω√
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

  // ø¯∫ª∞˙ Out¿Ã µø¿œ«“ ∞ÊøÏ «•Ω√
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

  // Clip Name
  T := R;
  InflateRect(T, -1, -1);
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

    // ¿¸√º ªÁ∞¢øµø™ «¡∑π¿”
    Canvas.Brush.Color := $00828C8E;
    Canvas.FrameRect(R);

    // Panel Fill Rect
    InflateRect(R, -1, -1);
    Canvas.Brush.Color := $00C2D2D4;
    Canvas.FillRect(R);

    // Mark ±∏∞£ √≥∏Æ
    DrawMark(Canvas);

    // Track √≥∏Æ
    for I := 0 to Tracks.Count - 1 do
    begin
      DrawTrack(Canvas, Tracks[I]);
    end;
  end;
  Canvas.Draw(0, 0, FCanvasBitmap);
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
  Message.Result := 1;
end;

{ TTLVideoComposition }

constructor TTLVideoComposition.Create(AGroup: TTLGroup; AIndex: Integer);
begin
  inherited Create(AGroup, AIndex);
  AGroup.TimeLine.VideoCompositionList.Add(Self);
end;

destructor TTLVideoComposition.Destroy;
var
  ItemIndex: Integer;
begin
  ItemIndex := TimeLine.VideoCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.VideoCompositionList.Delete(ItemIndex);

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
  AGroup.TimeLine.AudioCompositionList.Add(Self);
end;

destructor TTLAudioComposition.Destroy;
var
  ItemIndex: Integer;
begin
  ItemIndex := TimeLine.AudioCompositionList.IndexOf(Self);
  if ItemIndex >= 0 then
    TimeLine.AudioCompositionList.Delete(ItemIndex);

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
  if FTimeLine = nil then exit;

  with FTimeLine.AudioGroup do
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

    if P.X < 1 then Perform(WM_HSCROLL, SB_LINELEFT, 0)
    else if P.X > (ClientWidth - 1) then
      Perform(WM_HSCROLL, SB_LINERIGHT, 0);
  end;
end;

end.
