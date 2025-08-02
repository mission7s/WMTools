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
  TTLVideoPanel = class;
  TTLAudioPanel = class;
  TTLVideoSubPanel = class;
  TTLAudioSubPanel = class;
  TTLSplitThread = class;
  TTLSplitter = class;
  TTLSplitterThread = class;
  TWMTimeLine = class;

  TTLFrameNumberNotifyEvent = procedure(Sender: TObject; FrameNumber: Integer) of object;
  TTLVideoPanelDrawEvent = procedure(Sender: TObject; Panel: TTLVideoSubPanel;
    Index: Integer) of object;
  TTLAudioPanelDrawEvent = procedure(Sender: TObject; Panel: TTLAudioSubPanel;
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
    FIsRectangle: Boolean;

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

    FVideoPanel: TTLVideoPanel;
    FAudioPanel: TTLAudioPanel;

    FVideoCount: Integer;
    FVideoSubPanels: TList;

    FAudioCount: Integer;
    FAudioSubPanels: TList;

    FErase: Boolean;

//    FSplitter: TTLSplitter;

//    FSplitterThread: TTLSplitterThread;
    FIsDrawRail: Boolean;

    FNewAppProc, FOldAppProc: TFarProc;

    FOnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent;
    FOnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent;
    FOnVideoPanelDrawEvent: TTLVideoPanelDrawEvent;
    FOnAudioPanelDrawEvent: TTLAudioPanelDrawEvent;
    FOnScrollEvent: TTLScrollEvent;
    FOnSizeChangedEvent: TNotifyEvent;

    function GetHeaderProperty: TTLHeaderProperty;
    procedure SetHeaderProperty(const Value: TTLHeaderProperty);
    procedure SetFrameNumber(const Value: Integer);
    procedure SetVideoCount(const Value: Integer);
    procedure SetAudioCount(const Value: Integer);
    function GetVideoSubPanel(Index: Integer): TTLVideoSubPanel;
    procedure SetVideoSubPanel(Index: Integer; Value: TTLVideoSubPanel);
    function GetAudioSubPanel(Index: Integer): TTLAudioSubPanel;
    procedure SetAudioSubPanel(Index: Integer; Value: TTLAudioSubPanel);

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

    procedure CreateVideoSubPanels(ACount: Integer);
    procedure AdjustVideoSubPanels;

    procedure CreateAudioSubPanels(ACount: Integer);
    procedure AdjustAudioSubPanels;

    procedure UpdateScrollRange;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;

    procedure GradientFillRect(Orient: TGradientOrientation; Canvas: TCanvas; Rect: TRect;
                StarTColor, EndColor: TColor);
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

    function GetFrameNumberFromXPos(X: Integer): Integer;
    function GetXPosFromFrameNumber(F: Integer): Integer;
    procedure ZoomToFit;

    procedure ViewSplitter;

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
    property VideoSubPanels[Index: Integer]: TTLVideoSubPanel read GetVideoSubPanel write SetVideoSubPanel; default;
    property AudioSubPanels[Index: Integer]: TTLAudioSubPanel read GetAudioSubPanel write SetAudioSubPanel;
    property VideoPanel: TTLVideoPanel read FVideoPanel;
    property AudioPanel: TTLAudioPanel read FAudioPanel;

    property IsRectangle: Boolean read FIsRectangle;
    property Rectangle: TRect read FRectangle write SetRectangle;
  published
    { Published declarations }
    property Align;
    property Anchors;
    property ParentFont;
    property TabStop;
//    property Color;

    property HeaderProperty: TTLHeaderProperty read FHeaderProperty write SetHeaderProperty;
    property VideoCount: Integer read FVideoCount write SetVideoCount default 1;
    property AudioCount: Integer read FAudioCount write SetAudioCount default 1;

    property OnFrameNumberChangedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberChangedEvent write FOnFrameNumberChangedEvent;
    property OnFrameNumberSelectedEvent: TTLFrameNumberNotifyEvent read FOnFrameNumberSelectedEvent write FOnFrameNumberSelectedEvent;
    property OnVideoPanelDrawEvent: TTLVideoPanelDrawEvent read FOnVideoPanelDrawEvent write FOnVideoPanelDrawEvent;
    property OnAudioPanelDrawEvent: TTLAudioPanelDrawEvent read FOnAudioPanelDrawEvent write FOnAudioPanelDrawEvent;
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

    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;
  public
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

  TTLVideoPanel = class(TCustomControl)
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
//    procedure DrawTime;
    procedure DrawRail;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine: TWMTimeLine read FTimeLine;
  published
    { Published declarations }
  end;

  TTLAudioPanel = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FXScrollPos: Integer;
    FXScrollMin: Integer;
    FXScrollMax: Integer;
    FXScrollSaveMax: Integer;

    FVScrollPos: Integer;
    FVScrollMin: Integer;
    FVScrollMax: Integer;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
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
//    procedure DrawTime;
    procedure Paint; override;

    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
    property TimeLine: TWMTimeLine read FTimeLine;
  published
    { Published declarations }
  end;

  TTLVideoTrack = class(TCollectionItem)
  private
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
    function GetVideoSubPanel: TTLVideoSubPanel;
    procedure SetIndex(Value: Integer); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;

    property InPoint: Integer read FInPoint write SetInPoint;
    property OutPoint: Integer read FOutPoint write SetOutPoint;
    property Duration: Integer read FDuration write SetDuration;

    property OrgInPoint: Integer read FOrgInPoint write FOrgInPoint;
    property OrgOutPoint: Integer read FOrgOutPoint write FOrgOutPoint;
    property OrgDuration: Integer read FOrgDuration write FOrgDuration;

    property FileName: String read FFileName write SetFileName;
    property Selected: Boolean read FSelected write SetSelected;
  end;

  TTLVideoTrackClass = class of TTLVideoTrack;

  TTLVideoTracks = class(TCollection)
  private
    FVideoSubPanel: TTLVideoSubPanel;
    function GetTrack(Index: Integer): TTLVideoTrack;
    procedure SetTrack(Index: Integer; Value: TTLVideoTrack);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AVideoSubPanel: TTLVideoSubPanel; ATrackClass: TTLVideoTrackClass);
    function Add: TTLVideoTrack;

    property VideoSubPanel: TTLVideoSubPanel read FVideoSubPanel;
    property Items[Index: Integer]: TTLVideoTrack read GetTrack write SetTrack; Default;
  end;

  TTLVideoSubPanel = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FVideoPanel: TTLVideoPanel;
    FIndex: Integer;

    FTracks: TTLVideoTracks;
    FSelectedTrack: TTLVideoTrack;

    function GetTrackByXPos(X: Integer): TTLVideoTrack;

    procedure SetTracks(Value: TTLVideoTracks);
    procedure SetSelectedTrack(Value: TTLVideoTrack);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
//    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawRail;
    procedure DrawMark(ABitmap: TBitmap);
    procedure Paint; override;
    procedure DrawPanel;

    constructor Create(AVideoPanel: TTLVideoPanel; AIndex: Integer);
    destructor Destroy; override;
  public
    { Public declarations }
    property Canvas;
    property TimeLine: TWMTimeLine read FTimeLine;
    property VideoPanel: TTLVideoPanel read FVideoPanel;
    property Tracks: TTLVideoTracks read FTracks write SetTracks;
    property SelectedTrack: TTLVideoTrack read FSelectedTrack write SetSelectedTrack;
  published
    { Published declarations }
  end;

  TTLAudioTrack = class(TCollectionItem)
  private
    FInPoint: Integer;
    FOutPoint: Integer;

    procedure SetInPoint(const Value: Integer);
    procedure SetOutPoint(const Value: Integer);
  protected
    function GetAudioSubPanel: TTLAudioSubPanel;
    procedure SetIndex(Value: Integer); override;
  public
    constructor Create(ACollection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;

    property InPoint: Integer read FInPoint write SetInPoint;
    property OutPoint: Integer read FOutPoint write SetOutPoint;
  end;

  TTLAudioTrackClass = class of TTLAudioTrack;

  TTLAudioTracks = class(TCollection)
  private
    FAudioSubPanel: TTLAudioSubPanel;
    function GetTrack(Index: Integer): TTLAudioTrack;
    procedure SetTrack(Index: Integer; Value: TTLAudioTrack);
  protected
    function GetOwner: TPersistent; override;
    procedure Update(Item: TCollectionItem); override;
  public
    constructor Create(AAudioSubPanel: TTLAudioSubPanel; ATrackClass: TTLAudioTrackClass);
    function Add: TTLAudioTrack;

    property AudioSubPanel: TTLAudioSubPanel read FAudioSubPanel;
    property Items[Index: Integer]: TTLAudioTrack read GetTrack write SetTrack; default;
  end;

  TTLAudioSubPanel = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    FAudioPanel: TTLAudioPanel;
    FIndex: Integer;

    FTracks: TTLAudioTracks;
    FSaveCursor: TCursor;

    procedure SetTracks(Value: TTLAudioTracks);

    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
//    procedure CreateParams(var Params: TCreateParams); override;
    procedure DrawMark(ABitmap: TBitmap);
    procedure Paint; override;
    procedure DrawPanel;

    constructor Create(AAudioPanel: TTLAudioPanel; AIndex: Integer);
    destructor Destroy; override;
  public
    { Public declarations }
    property Canvas;
    property TimeLine: TWMTimeLine read FTimeLine;
    property AudioPanel: TTLAudioPanel read FAudioPanel;
    property Tracks: TTLAudioTracks read FTracks write SetTracks;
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

  TTLSplitterThread = class(TThread)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TWMTimeLine);
    destructor Destroy; override;
  end;

  TTLSplitter = class(TCustomControl)
  private
    { Private declarations }
    FTimeLine: TWMTimeLine;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    { Protected declarations }
    Procedure CreateParams( Var params: TCreateParams ); override;

    procedure Paint; override;

//    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(ATimeLine: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
  published
    { Published declarations }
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
    R.Top := FVideoPanel.Top + FVideoPanel.Height;
    R.Bottom := FAudioPanel.Top;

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
  AdjustVideoSubPanels;
  AdjustAudioSubPanels;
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
  FVideoSubPanels := TList.Create;
  FVideoCount := 1;

  FAudioSubPanels := TList.Create;
  FAudioCount := 1;


  FHeaderProperty := TTLHeaderProperty.Create(Self);

  FHeader := TTLHeader.Create(Self);
{  FHeader.Left := 0;
  FHeader.Top := 0;
  FHeader.Width := ClientWidth;
  FHeader.Height := 50; }
//  exit;
  FAudioPanel := TTLAudioPanel.Create(Self);
  FVideoPanel := TTLVideoPanel.Create(Self);

  FSplit := -1;
  FIsSplit := True;
  FErase := False;

  FIsDrawRail := False;
  FIsActive := False;
  FIsClickActive := False;
  FIsDrawComplete := False;
//  FXScrollPos := 0;

  FIsRectangle := False;

  FFrameNumber := 0;
  FInSplitter := False;
  FMarkIn := -1;
  FMarkOut := -1;

  FSplitThread := TTLSplitThread.Create(Self, 20);

  CreateVideoSubPanels(FVideoCount);
  CreateAudioSubPanels(FAudioCount);

//  FSplitter := TTLSplitter.Create(Self);

//  FSplitterThread := TTLSplitterThread.Create(Self);
//  FSplitterThread.Resume;
end;

destructor TWMTimeLine.Destroy;
var
  I: Integer;
begin
//  FSplitterThread.Terminate;
  for I := 0 to FVideoSubPanels.Count - 1 do
    if Assigned(FVideoSubPanels[I]) then TTLVideoSubPanel(FVideoSubPanels[I]).Free;
  FVideoSubPanels.Free;

  for I := 0 to FAudioSubPanels.Count - 1 do
    if Assigned(FAudioSubPanels[I]) then TTLAudioSubPanel(FAudioSubPanels[I]).Free;
  FAudioSubPanels.Free;

//  FSplitter.Free;
  FSplitThread.Terminate;
  FVideoPanel.Free;
  FAudioPanel.Free;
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
    CreateVideoSubPanels(Value);
    AdjustVideoSubPanels;
    FVideoCount := Value;
  end;
end;

procedure TWMTimeLine.SetAudioCount(const Value: Integer);
begin
  if Value < 1 then exit;

  if FAudioCount <> Value then
  begin
    CreateAudioSubPanels(Value);
    AdjustAudioSubPanels;
    FAudioCount := Value;
  end;
end;

procedure TWMTimeLine.CreateVideoSubPanels(ACount: Integer);
var
  I: Integer;
  Panel: TTLVideoSubPanel;
begin
  if ACount <= 0 then exit;

  if FVideoSubPanels.Count < ACount then
  begin
    for I := FVideoSubPanels.Count to ACount - 1 do
    begin
      Panel := TTLVideoSubPanel.Create(FVideoPanel, I - 1);
      FVideoSubPanels.Add(Panel);
    end;
  end
  else if FVideoSubPanels.Count > ACount then
  begin
    for I := FVideoSubPanels.Count - 1 downto ACount do
    begin
      TTLVideoSubPanel(FVideoSubPanels[I]).Free;
      FVideoSubPanels.Delete(I);
    end;
  end;
end;

procedure TWMTimeLine.CreateAudioSubPanels(ACount: Integer);
var
  I: Integer;
  Panel: TTLAudioSubPanel;
begin
  if ACount <= 0 then exit;

  if FAudioSubPanels.Count < ACount then
  begin
    for I := FAudioSubPanels.Count to ACount - 1 do
    begin
      Panel := TTLAudioSubPanel.Create(FAudioPanel, I - 1);
      FAudioSubPanels.Add(Panel);
    end;
  end
  else if FAudioSubPanels.Count > ACount then
  begin
    for I := FAudioSubPanels.Count - 1 downto ACount do
    begin
      TTLAudioSubPanel(FAudioSubPanels[I]).Free;
      FAudioSubPanels.Delete(I);
    end;
  end;
end;

function TWMTimeLine.GetVideoSubPanel(Index: Integer): TTLVideoSubPanel;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FVideoSubPanels.Count - 1 then exit;
  Result := TTLVideoSubPanel(FVideoSubPanels[Index]);
end;

procedure TWMTimeLine.SetVideoSubPanel(Index: Integer; Value: TTLVideoSubPanel);
begin
  VideoSubPanels[Index].Assign(Value);
end;

function TWMTimeLine.GetAudioSubPanel(Index: Integer): TTLAudioSubPanel;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FAudioSubPanels.Count - 1 then exit;
  Result := TTLAudioSubPanel(FAudioSubPanels[Index]);
end;

procedure TWMTimeLine.SetAudioSubPanel(Index: Integer; Value: TTLAudioSubPanel);
begin
  AudioSubPanels[Index].Assign(Value);
end;

function TWMTimeLine.GetXScrollPos: Integer;
begin
  Result := FAudioPanel.FXScrollPos;
end;

function TWMTimeLine.GetXScrollMin: Integer;
begin
  Result := FAudioPanel.FXScrollMin;
end;

function TWMTimeLine.GetXScrollMax: Integer;
begin
  Result := FAudioPanel.FXScrollMax;
end;

function TWMTimeLine.GetVVScrollPos: Integer;
begin
  Result := FVideoPanel.FVScrollPos;
end;

function TWMTimeLine.GetVVScrollMin: Integer;
begin
  Result := FVideoPanel.FVScrollMin;
end;

function TWMTimeLine.GetVVScrollMax: Integer;
begin
  Result := FVideoPanel.FVScrollMax;
end;

function TWMTimeLine.GetVAScrollPos: Integer;
begin
  Result := FAudioPanel.FVScrollPos;
end;

function TWMTimeLine.GetVAScrollMin: Integer;
begin
  Result := FAudioPanel.FVScrollMin;
end;

function TWMTimeLine.GetVAScrollMax: Integer;
begin
  Result := FAudioPanel.FVScrollMax;
end;

function TWMTimeLine.GetVideoSubHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FVideoCount - 1 do
  begin
    Inc(Result, VideoSubPanels[I].Height);
  end;
  Dec(Result, 2);
end;

function TWMTimeLine.GetAudioSubHeight: Integer;
var
  I: Integer;
begin
  Result := 0;
  for I := 0 to FAudioCount - 1 do
  begin
    Inc(Result, AudioSubPanels[I].Height);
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
    VideoSubPanels[0].DrawPanel;
    AudioSubPanels[0].DrawPanel;
    VideoSubPanels[0].DrawMark;
    AudioSubPanels[0].DrawMark; }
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
    VideoSubPanels[0].DrawPanel;
    AudioSubPanels[0].DrawPanel;
    VideoSubPanels[0].DrawMark;
    AudioSubPanels[0].DrawMark; }
//    DrawNext;
    Invalidate;
  end;
end;

procedure TWMTimeLine.SetRectangle(Value: TRect);
var
  I, J, V, InXPos, OutXPos: Integer;
  R: TRect;
  VTrack: TTLVideoTrack;
  ATrack: TTLAudioTrack;
begin
  if not EqualRect(FRectangle, Value) then
  begin
    FRectangle := Value;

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
        for J := 0 to VideoSubPanels[I].Tracks.Count - 1 do
        begin
//          VideoSubPanels[I].SelectedTrack := nil;
          VTrack  := VideoSubPanels[I].Tracks[J];
          InXPos  := GetXPosFromFrameNumber(VTrack.InPoint);
          OutXPos := GetXPosFromFrameNumber(VTrack.OutPoint);
          if ((InRange(VideoSubPanels[I].Top, R.Top, R.Bottom)) or (InRange(VideoSubPanels[I].Top + VideoSubPanels[I].Height, R.Top, R.Bottom))) and
             ((InRange(InXPos, R.Left, R.Right)) or (InRange(OutXPos, R.Left, R.Right))) then
            VideoSubPanels[I].SelectedTrack := VTrack
          else VTrack.Selected := False;
        end;
    end;
  end;
end;

procedure TWMTimeLine.AdjustVideoSubPanels;
var
  I: Integer;
  Panel: TTLVideoSubPanel;
  PanelTop, PanelHeight: Integer;
begin
  if FVideoSubPanels.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoPanel.ClientHeight + FVideoSubPanels.Count - 1) div FVideoSubPanels.Count;
  if FVideoPanel.ClientHeight > GetVideoSubHeight then
    PanelTop := FVideoPanel.ClientHeight - VVScrollPos
  else PanelTop := GetVideoSubHeight - VVScrollPos;

  for I := 0 to FVideoSubPanels.Count - 1 do
  begin
    Panel := FVideoSubPanels[I];
    Panel.Width := FVideoPanel.ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop - Panel.Height + 1;// - I;
    PanelTop := Panel.Top;
//    Panel.Paint;
  end;
end;

procedure TWMTimeLine.AdjustAudioSubPanels;
var
  I: Integer;
  Panel: TTLAudioSubPanel;
  PanelTop, PanelHeight: Integer;
begin
  if FAudioSubPanels.Count <= 0 then exit;

//  PanelHeight := 72;//(FVideoPanel.ClientHeight + FVideoSubPanels.Count - 1) div FVideoSubPanels.Count;
  PanelTop := -VAScrollPos;

  for I := 0 to FAudioSubPanels.Count - 1 do
  begin
    Panel := FAudioSubPanels[I];
    Panel.Width := FAudioPanel.ClientWidth;
//    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop;
    PanelTop := Panel.Top + Panel.Height - 1;// + I;
//    Panel.Paint;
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
  R.Bottom := FVideoPanel.Top - 1;
  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R); }

  R := ClientRect;
  R.Left := R.Left + 1;
  R.Top := FVideoPanel.Top + FVideoPanel.Height;
  R.Bottom := FAudioPanel.Top;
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
    with FAudioPanel do
    begin
//      ShowMessage(IntToStr(FAudioPanel.ClientWidth - 2));
//      ShowMessage(IntToStr(Trunc((FFrameCount / FFrameSkip) * FFrameGap)));
      if ((FAudioPanel.ClientWidth - 2) < Trunc((FFrameCount / FFrameSkip) * FFrameGap)) then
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

      if FAudioPanel.ClientHeight < GetAudioSubHeight then
      begin
        FVScrollMin := 0;
        FVScrollMax := GetAudioSubHeight;
        FVScrollPos := GetScrollPos(Handle, SB_VERT);
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := FAudioPanel.ClientHeight;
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
    with FVideoPanel do
    begin
      if FVideoPanel.ClientHeight < GetVideoSubHeight then
      begin
        GetScrollInfo(Handle, SB_VERT, ScrollInfo);
        if (FVScrollMax = 0) or (FVScrollPos + ScrollInfo.nPage = FVScrollMax + 1) then
          FVScrollPos := GetVideoSubHeight - FVideoPanel.ClientHeight + 1
        else FVScrollPos := GetScrollPos(Handle, SB_VERT);
        FVScrollMin := 0;
        FVScrollMax := GetVideoSubHeight;
        with ScrollInfo do
        begin
          cbSize := sizeof(TScrollInfo);
          fMask := SIF_ALL;
          nPage := FVideoPanel.ClientHeight;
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
        FVScrollPos := FVScrollMax;//GetVideoSubHeight - FVideoPanel.ClientHeight + 1;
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
  FControl.AdjustAudioSubPanels;
  FControl.Invalidate;}


  with FAudioPanel, FHeaderProperty do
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
    Self.Invalidate;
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
  FVideoPanel.Width := Msg.Width;// - GetSystemMetrics(SM_CXVSCROLL);
  FAudioPanel.Width := Msg.Width;// - GetSystemMetrics(SM_CXVSCROLL);

  FVideoPanel.Height := (Msg.Height - FHeaderProperty.HeaderHeight - GetSystemMetrics(SM_CYHSCROLL) - 2) div 2;
  FAudioPanel.Height := Msg.Height - FHeaderProperty.HeaderHeight - FVideoPanel.Height - 2;// - + GetSystemMetrics(SM_CXHSCROLL);
  FVideoPanel.Top := FHeaderProperty.HeaderHeight;
  FAudioPanel.Top := FHeaderProperty.HeaderHeight + FVideoPanel.Height + 2;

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
  AdjustVideoSubPanels;
  AdjustAudioSubPanels;
  Invalidate; }

//  Paint;
{  FVideoPanel.Paint;
  FAudioPanel.Paint;

  VideoSubPanels[0].Paint;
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

  FMarkCanvas := TCanvas.Create;
  FMarkCanvas.Handle := FMarkDC;

  FLineBitmap := TBitmap.Create;
  FRailBitmap := TBitmap.Create;
  FSplitBitmap := TBitmap.Create;
  FMarkBitmap := TBitmap.Create;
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

//    if P.X > FAudioPanel.ClientWidth - 1 then exit;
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

//    if P.X >= FAudioPanel.ClientWidth - 1 then exit;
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
    with FAudioPanel, FHeaderProperty do
    begin
      Result := Trunc((X + FXScrollPos - 1) / (FrameGap / FrameSkip));
      if (Result < 1) then Result := 0;
    end;
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
//  if F <= 0 then Result := 0
//  else
    with FAudioPanel, FHeaderProperty do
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
    FFrameSkip := Round((FFrameCount) / (FAudioPanel.ClientWidth - 2) * FFrameGap);
    if ((FAudioPanel.ClientWidth - 2) < ((FFrameCount div FFrameSkip) * FFrameGap)) then
    begin
      FFrameGap := Trunc((FAudioPanel.ClientWidth - 2) / (FFrameCount / FrameSkip));
    end;

    if FFrameSkip <= 1 then
    begin
      FFrameGap := (FAudioPanel.ClientWidth - 2) div FFrameCount;
      FFrameSkip := 1;
    end;
    UpdateScrollRange;
//    FHeader.DrawTime;
//    FControl.VideoSubPanels[0].DrawPanel;
//    FControl.AudioSubPanels[0].DrawPanel;
//    DrawNext;

    Invalidate;
//    FControl.UpdateScrollRange;
//    VideoSubPanels[0].Paint;
//    AudioSubPanels[0].Paint;
//    FHeader.Paint;
  end;
//  ShowMessage(IntToStr(GetFrameNumberFromXPos(ClientWidth - 1)));
end;

procedure TWMTimeLine.ViewSplitter;
var
  ScrollUnit: Integer;
  SplitPos, NewPos, DivPos: Integer;
begin
  with FAudioPanel, FHeaderProperty do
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

procedure TWMTimeLine.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  SplitPos: Integer;
  P: TPoint;
  I, J, V, InXPos, OutXPos: Integer;
  R: TRect;
  VTrack: TTLVideoTrack;
  ATrack: TTLAudioTrack;
  NewSelected: TTLVideoTrack;
begin
  inherited MouseDown(Button, Shift, X, Y);
//              TForm1(GetParentForm(Self)).Memo1.Lines.Add('MouseDown');
  if Button = mbLeft then
  begin
    SetFocus;
    SplitPos := GetXPosFromFrameNumber(FrameNumber);

    GetCursorPos(P);
    P := FAudioPanel.ScreenToClient(P);
    if InRange(P.X, 1, FAudioPanel.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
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
{    end
    else
    begin
      // Track select checking
      // Video track
      for I := 0 to VideoCount - 1 do
      begin
        NewSelected := VideoSubPanels[I].GetTrackByXPos(X);
        if NewSelected <> nil then
        begin
          if not (ssShift in Shift) then
          begin
            VideoSubPanels[I].SelectedTrack := nil;
            VideoSubPanels[I].SelectedTrack := NewSelected;
          end
          else
          begin
            if NewSelected.Selected then
            begin
              NewSelected.Selected := False;
            end
            else VideoSubPanels[I].SelectedTrack := NewSelected;
          end;
        end
        else
        begin
          VideoSubPanels[I].SelectedTrack := NewSelected;
        end;
      end;  }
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
      if InRange(X, 1, FAudioPanel.ClientWidth - 1) then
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
      GetCursorPos(P);
      P := ScreenToClient(P);
      if IsRectangle then
      begin
        DrawRectangle;
        Rectangle := Rect(Rectangle.Left, Rectangle.Top, P.X, P.Y);
      end
      else
      begin
        Screen.Cursor := crCross;
        FIsRectangle := True;
        Rectangle := Rect(P.X, P.Y, P.X, P.Y);
      end;

      DrawRectangle;
    end
    else
    begin
      SplitPos := GetXPosFromFrameNumber(FrameNumber);

      GetCursorPos(P);
      P := FAudioPanel.ScreenToClient(P);
      if InRange(P.X, 1, FAudioPanel.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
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
  if InRange(X, 1, FAudioPanel.ClientWidth - 1) then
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
  P := FAudioPanel.ScreenToClient(P);
  if InRange(P.X, 1, FAudioPanel.ClientWidth - 1) and InRange(P.X, SplitPos - 5, SplitPos + 5) then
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
//    FControl.VideoSubPanels[0].Paint;
   //FControl.AudioSubPanels[0].Paint;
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
//    FControl.VideoSubPanels[0].Paint;
   //FControl.AudioSubPanels[0].Paint;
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
//    FControl.VideoSubPanels[0].Paint;
   //FControl.AudioSubPanels[0].Paint;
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
//    FControl.VideoSubPanels[0].Paint;
   //FControl.AudioSubPanels[0].Paint;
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
//    FControl.VideoSubPanels[0].Paint;
   //FControl.AudioSubPanels[0].Paint;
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
  BlendFunction: TBlendFunction;
begin
  inherited;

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
      iPos := Trunc(I * (FrameGap / FrameSkip)) - FTimeLine.FAudioPanel.FXScrollPos + 1;//// (I / FrameSkip) * FrameGap - FControl.FAudioPanel.FXScrollPos + 1;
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
  R.Top := FTimeLine.FVideoPanel.Top + FTimeLine.FVideoPanel.Height;
  R.Bottom := FTimeLine.FAudioPanel.Top;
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
  if not InRange(P.X, 1, FTimeLine.FAudioPanel.ClientWidth - 1) and (Screen.Cursor = crHSplit) then Screen.Cursor := CrDefault;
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
  if InRange(X, 1, FAudioPanel.ClientWidth - 1) then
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
    R.Top := FTimeLine.FVideoPanel.Top + FTimeLine.FVideoPanel.Height;
    R.Bottom := FTimeLine.FAudioPanel.Top;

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

{ TTLVideoPanel }

constructor TTLVideoPanel.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];//, csAcceptsControls];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FVScrollPos := 0;
//  Align  := alTop;
end;

destructor TTLVideoPanel.Destroy;
begin
  inherited Destroy;
end;

procedure TTLVideoPanel.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := (Params.Style or WS_VSCROLL) and not WS_HSCROLL;
  with Params do
  begin
//    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end;
end;

procedure TTLVideoPanel.DrawRail;
var
  P: TPoint;
begin
  inherited;
    P.Y := FTimeLine.FHeaderProperty.HeaderHeight;
    P.X := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FrameNumber);
//    P.Y := Top + 2;
  with FTimeLine.FHeaderProperty do
  begin
    Canvas.Pen.Color := clRed;
    Canvas.MoveTo(P.X, 0);
    Canvas.LineTo(P.X, Height);
  end;
end;

procedure TTLVideoPanel.Paint;
var
  R: TRect;
  P: TPoint;
  I: Integer;
  Panel: TTLVideoSubPanel;
  PanelTop, PanelHeight: Integer;
begin
  inherited;
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(ClientRect);

  R := ClientRect;
  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $0097A3A5;
  for I := FTimeLine.FVideoSubPanels.Count - 1 downto 0 do
  begin
    Panel := FTimeLine.FVideoSubPanels[I];
    R.Bottom := Panel.Top + 1;
    Canvas.FillRect(R);

    R.Top := Panel.Top + Panel.Height - 1;
  end;

{  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Bottom := FControl.VideoSubPanels[0].Top;
  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);  }

//  DrawRail;
{    P.Y := FControl.FHeaderProperty.HeaderHeight;
    P.X := FControl.GetXPosFromFrameNumber(FControl.FrameNumber);
//    P.Y := Top + 2;
  with FControl.FHeaderProperty do
  begin
    Canvas.Pen.Color := clRed;
    Canvas.MoveTo(P.X, 0);
    Canvas.LineTo(P.X, Height);
//  with P do PatBlt(Canvas.Handle, X, 0, 1, Height, PATCOPY);

  {  Canvas.MoveTo(0, 0);
  Canvas.LineTo(ClientWidth - 1, 0);
  Canvas.MoveTo(0, 0);
  Canvas.LineTo(0, ClientHeight - 1);
  Canvas.MoveTo(ClientWidth - 1, 0);
  Canvas.LineTo(ClientWidth - 1, ClientHeight - 1); }
{  end; }
end;

procedure TTLVideoPanel.WMVScroll(var Message: TWMVScroll);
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
  FTimeLine.AdjustVideoSubPanels;
  FTimeLine.Invalidate;
end;

procedure TTLVideoPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  FTimeLine.MouseDown(Button, Shift, X, Y);
end;

procedure TTLVideoPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  FTimeLine.MouseMove(Shift, X, Y);
end;

procedure TTLVideoPanel.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FTimeLine.MouseUp(Button, Shift, X, Y);
end;

procedure TTLVideoPanel.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
  Message.Result := 1;
  exit;
{Canvas.Brush.Color := $00797979;
  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
    FrameRect(Message.DC, R, Canvas.Brush.Handle);
    R := ClientRect;
    R.Top := FAudioPanel.Top - 2;
    R.Bottom := FAudioPanel.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Bottom := FHeaderProperty.HeaderHeight;
    R.Left := FHeader.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle);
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
end;

{ TTLAudioPanel }

constructor TTLAudioPanel.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle := ControlStyle + [csOpaque];//, csAcceptsControls];

  FTimeLine := ATimeLine;
  Parent := ATimeLine;

  FXScrollSaveMax := 0;
  FVScrollPos := 0;
//  Align  := alTop;
end;

destructor TTLAudioPanel.Destroy;
begin
  inherited Destroy;
end;

procedure TTLAudioPanel.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_VSCROLL or WS_HSCROLL;
  with Params do
  begin
//    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end;
end;

procedure TTLAudioPanel.Paint;
var
  R: TRect;
  I: Integer;
  Panel: TTLAudioSubPanel;
  PanelTop, PanelHeight: Integer;
begin
  inherited;
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(ClientRect);

  R := ClientRect;
  InflateRect(R, -1, -1);
  Canvas.Brush.Color := $0097A3A5;
  for I := FTimeLine.FAudioSubPanels.Count - 1 downto 0 do
  begin
    Panel := FTimeLine.FAudioSubPanels[I];
    R.Top := Panel.Top + Panel.Height;
    Canvas.FillRect(R);

    R.Bottom := Panel.Top + 1;
  end;
{begin
  inherited;
  Canvas.Brush.Color := $00797979;
  Canvas.FrameRect(ClientRect);

  R := ClientRect;
  InflateRect(R, -1, -1);
  R.Top := FControl.AudioSubPanels[0].Top + FControl.AudioSubPanels[0].Height;
  Canvas.Brush.Color := $0097A3A5;
  Canvas.FillRect(R);  }

  {  Canvas.MoveTo(0, 0);
  Canvas.LineTo(ClientWidth - 1, 0);
  Canvas.MoveTo(0, 0);
  Canvas.LineTo(0, ClientHeight - 1);
  Canvas.MoveTo(ClientWidth - 1, 0);
  Canvas.LineTo(ClientWidth - 1, ClientHeight - 1); }
end;

procedure TTLAudioPanel.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  NewPos: Longint;
begin
  inherited;//WMHScroll(Message);
  FTimeLine.WMHScroll(Message);
end;

procedure TTLAudioPanel.WMVScroll(var Message: TWMVScroll);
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
  FTimeLine.AdjustAudioSubPanels;
  FTimeLine.Invalidate;
end;

procedure TTLAudioPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  FTimeLine.MouseDown(Button, Shift, X, Y);
end;

procedure TTLAudioPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  FTimeLine.MouseMove(Shift, X, Y);
end;

procedure TTLAudioPanel.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FTimeLine.MouseUp(Button, Shift, X, Y);
end;

procedure TTLAudioPanel.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

{ TTLVideoTrack }

constructor TTLVideoTrack.Create(ACollection: TCollection);
var
  VideoSubPanel: TTLVideoSubPanel;
begin
{  AudioSubPanel := nil;
  if Assigned(Collection) and (Collection is TTLVideoTracks) then
    AudioSubPanel := TTLVideoTracks(Collection).AudioSubPanel;
  if Assigned(Grid) then
    AudioSubPanel.BeginLayout; }
//  try
    inherited Create(ACollection);
    FInPoint := 0;
    FOutPoint := 0;
{  finally
    if Assigned(AudioSubPanel) then
      AudioSubPanel.EndLayout;
  end; }
end;

destructor TTLVideoTrack.Destroy;
begin
  inherited Destroy;
end;

procedure TTLVideoTrack.Assign(Source: TPersistent);
begin
  if Source is TTLVideoTrack then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      InPoint   := TTLVideoTrack(Source).InPoint;
      OutPoint  := TTLVideoTrack(Source).OutPoint;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TTLVideoTrack.SetInPoint(const Value: Integer);
begin
  if FInPoint <> Value then
  begin
    FInPoint := Value;
    Changed(False);
  end;
end;

procedure TTLVideoTrack.SetOutPoint(const Value: Integer);
begin
  if FOutPoint <> Value then
  begin
    FOutPoint := Value;
    Changed(False);
  end;
end;

procedure TTLVideoTrack.SetDuration(const Value: Integer);
begin
  if FDuration <> Value then
  begin
    FDuration := Value;
  end;
end;

procedure TTLVideoTrack.SetFileName(const Value: String);
begin
  if FFileName <> Value then
  begin
    FFileName := Value;
    Changed(False);
  end;
end;

procedure TTLVideoTrack.SetSelected(const Value: Boolean);
begin
  if FSelected <> Value then
  begin
    FSelected := Value;
    Changed(False);
  end;
end;

function TTLVideoTrack.GetVideoSubPanel: TTLVideoSubPanel;
begin
  if Assigned(Collection) and (Collection is TTLVideoTracks) then
    Result := TTLVideoTracks(Collection).VideoSubPanel
  else
    Result := nil;
end;

procedure TTLVideoTrack.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

{ TTLVideoTracks }

constructor TTLVideoTracks.Create(AVideoSubPanel: TTLVideoSubPanel; ATrackClass: TTLVideoTrackClass);
begin
  inherited Create(ATrackClass);
  FVideoSubPanel := AVideoSubPanel;
end;

function TTLVideoTracks.Add: TTLVideoTrack;
begin
  Result := TTLVideoTrack(inherited Add);
end;

function TTLVideoTracks.GetTrack(Index: Integer): TTLVideoTrack;
begin
  Result := TTLVideoTrack(inherited Items[Index]);
end;

procedure TTLVideoTracks.SetTrack(Index: Integer; Value: TTLVideoTrack);
begin
  Items[Index].Assign(Value);
end;

function TTLVideoTracks.GetOwner: TPersistent;
begin
  Result := FVideoSubPanel;
end;

procedure TTLVideoTracks.Update(Item: TCollectionItem);
//var
//  Raw: Integer;
begin
  inherited Update(Item);
  VideoSubPanel.TimeLine.Invalidate;

  exit;
  
  if (FVideoSubPanel = nil) or (csLoading in FVideoSubPanel.ComponentState) then Exit;
  if Item = nil then
  begin
//    FAudioSubPanel.LayoutChanged;
  end
  else
  begin
//    Raw := FGrid.DataToRawColumn(Item.Index);
//    FAudioSubPanel.InvalidateCol(Raw);
//    FAudioSubPanel.ColWidths[Raw] := TTLVideoTrack(Item).Width;
  end;
end;

{ TTLVideoSubPanel }

constructor TTLVideoSubPanel.Create(AVideoPanel: TTLVideoPanel; AIndex: Integer);
begin
  inherited Create(AVideoPanel);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := AVideoPanel.TimeLine;
  FVideoPanel := AVideoPanel;
  Parent := AVideoPanel;
  FIndex := AIndex;

  Height := 72;
//  Align  := alTop;
  FTracks := TTLVideoTracks.Create(Self, TTLVideoTrack);
  FSelectedTrack := nil;
end;

destructor TTLVideoSubPanel.Destroy;
begin
  FTracks.Free;
  inherited Destroy;
end;

{procedure TTLVideoSubPanel.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  with Params do
  begin
//    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end;
end; }

procedure TTLVideoSubPanel.SetTracks(Value: TTLVideoTracks);
begin
  Tracks.Assign(Value);
end;

procedure TTLVideoSubPanel.SetSelectedTrack(Value: TTLVideoTrack);
var
  I: Integer;
begin
  if FSelectedTrack <> Value then
  begin
    if Value = nil then
    begin
      for I := 0 to Tracks.Count - 1 do
        Tracks[I].Selected := False;
    end
    else Value.Selected := True;
    FSelectedTrack := Value;
  end;
end;

function TTLVideoSubPanel.GetTrackByXPos(X: Integer): TTLVideoTrack;
var
  I, InXPos, OutXPos: Integer;
  Track: TTLVideoTrack;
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

procedure TTLVideoSubPanel.DrawRail;
var
  P: TPoint;
begin
  inherited;
    P.Y := FTimeLine.FHeaderProperty.HeaderHeight;
    P.X := FTimeLine.GetXPosFromFrameNumber(FTimeLine.FrameNumber);
//    P.Y := Top + 2;
  with FTimeLine.FHeaderProperty do
  begin
    Canvas.Pen.Color := clRed;
    Canvas.MoveTo(P.X, 0);
    Canvas.LineTo(P.X, Height);
  end;
end;

procedure TTLVideoSubPanel.DrawMark(ABitmap: TBitmap);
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
    ABitmap.Canvas.Draw(L, T, Bitmap);
  finally
    Bitmap.Free;
  end;

  // Top, Bottom Line 처리
  ABitmap.Canvas.Pen.Color := clBlue;
  ABitmap.Canvas.MoveTo(L, T);
  ABitmap.Canvas.LineTo(L + W, T);
  ABitmap.Canvas.MoveTo(L, T + H);
  ABitmap.Canvas.LineTo(L + W, T + H);
end;

procedure TTLVideoSubPanel.Paint;
var
  R, T: TRect;
  Bitmap: TBitmap;
  I: Integer;
  Track: TTLVideoTrack;
begin
  inherited;
  Bitmap := TBitmap.Create;
  try
    with Bitmap do
    begin
      Width   := ClientWidth;
      Height  := ClientHeight;

      R := Rect(0, 0, Width, Height);

      // 전체 사각영역 프레임
      Canvas.Brush.Color := $00828C8E;
      Canvas.FrameRect(R);

      // Panel Fill Rect
      InflateRect(R, -1, -1);
      Canvas.Brush.Color := $00C2D2D4;
      Canvas.FillRect(R);

      // Mark 구간 처리
      DrawMark(Bitmap);

      // Track 처리
      for I := 0 to Tracks.Count - 1 do
      begin
        Track := Tracks[I];
        R.Left  := FTimeLine.GetXPosFromFrameNumber(Track.InPoint);
        R.Right := FTimeLine.GetXPosFromFrameNumber(Track.OutPoint);

        // Track Fill Rect
        if Track.Selected then
        begin
          Canvas.Brush.Color := clGray;
          Canvas.FillRect(R);
        end
        else
        begin
          Canvas.Brush.Color := $00D3D7BD;
          Canvas.FillRect(R);
        end;

        // Left Bar
        Canvas.Pen.Color := $00E4E6D7;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Left, R.Bottom);

        // Top Bar
        Canvas.Pen.Color := $00E4E6D7;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right - 1, R.Top);

        // Right Bar
        Canvas.Pen.Color := $00828C8E;
        Canvas.MoveTo(R.Right - 1, R.Top);
        Canvas.LineTo(R.Right - 1, R.Bottom);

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

        // Clip Name
        T := R;
        InflateRect(T, -1, -1);
        T.Bottom := T.Top + 15;
        Canvas.Font := TimeLine.Font;
        if Track.Selected then
        begin
          Canvas.Brush.Color := $005E614D;
          Canvas.Font.Color  := clWhite;
        end
        else
        begin
          Canvas.Brush.Color := $00BBC19A;
          Canvas.Font.Color  := clBlack;
        end;
        Canvas.FillRect(T);
//        Canvas.Font.Size := 7;
        Canvas.TextRect(T, T.Left + 1, T.Top + 1, ExtractFileName(Track.FileName));

        // Selected
{        if Track.Selected then
        begin
          T := R;
          T.Top := T.Top + 15;
          Canvas.Brush.Color := clWhite;
//          PatBlt(Canvas.Handle, T.Left, T.Top, T.Right - T.Left - 1, 5, PATINVERT);

          PatBlt(Canvas.Handle, T.Right - 5, T.Top + 1, 4, T.Bottom - T.Top - 1, PATINVERT);
          PatBlt(Canvas.Handle, T.Left + 1, T.Bottom - 4, T.Right - T.Left - 6, 4, PATINVERT);
          PatBlt(Canvas.Handle, T.Left + 1, T.Top, 4, T.Bottom - T.Top - 4, PATINVERT);
        end; }
      end;
    end;
    Canvas.Draw(0, 0, Bitmap);
  finally
    Bitmap.Free;
  end;
end;

procedure TTLVideoSubPanel.DrawPanel;
begin
  if Assigned(FTimeLine.FOnVideoPanelDrawEvent) then
  begin
    FTimeLine.FOnVideoPanelDrawEvent(FTimeLine, Self, FIndex);
  end;
end;

procedure TTLVideoSubPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  SaveSelected, NewSelected: TTLVideoTrack;
begin
  inherited MouseDown(Button, Shift, X, Y);
{  if Button = mbLeft then
  begin
    NewSelected := GetTrackByXPos(X);
    if NewSelected <> nil then
    begin
      if not (ssShift in Shift) then
      begin
        SelectedTrack := nil;
        SelectedTrack := NewSelected;
      end
      else
      begin
        if NewSelected.Selected then
        begin
          NewSelected.Selected := False;
        end
        else SelectedTrack := NewSelected;
      end;
    end
    else
    begin
      SelectedTrack := NewSelected;
    end; }
{    if (SelectedTrack <> nil) then
    begin
      if not (ssShift in Shift) and (SaveSelected <> nil) and (SelectedTrack <> SaveSelected) then SaveSelected.Selected := False;
      SelectedTrack.Selected := True;
    end
    else if  not (ssShift in Shift) and (SaveSelected <> nil) then SaveSelected.Selected := False; }
//  end;

  FVideoPanel.MouseDown(Button, Shift, X, Y);
end;

procedure TTLVideoSubPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  I, L, R: Integer;
  Track: TTLVideoTrack;
begin
  inherited MouseMove(Shift, X, Y);

{  if (ssLeft in Shift) then
  begin
    if TimeLine.IsRectangle then
    begin
      L := TimeLine.Rectangle.Left;
      R := TimeLine.Rectangle.Right;
      for I := 0 to Tracks.Count - 1 do
      begin
        Track := Tracks[I];
        if (InRange(L, Track.InPoint, Track.OutPoint)) or (InRange(R, Track.InPoint, Track.OutPoint)) then
        begin
          Track.Selected := True;
        end
        else Track.Selected := False;
      end;
    end;
  end; }
  FVideoPanel.MouseMove(Shift, X, Y);
end;

procedure TTLVideoSubPanel.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FVideoPanel.MouseUp(Button, Shift, X, Y);
end;

procedure TTLVideoSubPanel.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
    Message.Result := 1;
  exit;
{  if not FFillBackGround then Message.Result := 1
  else inherited;

  exit;  }

{  if FFillBackGround then
  begin
    R := ClientRect;
    InflateRect(R, -1, -1);
    Canvas.Brush.Color := $00C2D2D4;
    FillRect(Message.DC, R, Canvas.Brush.Handle);
//  Canvas.FillRect(R);
    inherited Message.Result := 1;
  end
  else }Message.Result := 1;
{Canvas.Brush.Color := $00797979;
  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
    FrameRect(Message.DC, R, Canvas.Brush.Handle);
    R := ClientRect;
    R.Top := FAudioPanel.Top - 2;
    R.Bottom := FAudioPanel.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Bottom := FHeaderProperty.HeaderHeight;
    R.Left := FHeader.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle);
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
end;

{ TTLAudioTrack }

constructor TTLAudioTrack.Create(ACollection: TCollection);
var
  AudioSubPanel: TTLAudioSubPanel;
begin
{  AudioSubPanel := nil;
  if Assigned(Collection) and (Collection is TTLAudioTracks) then
    AudioSubPanel := TTLAudioTracks(Collection).AudioSubPanel;
  if Assigned(Grid) then
    AudioSubPanel.BeginLayout; }
//  try
    inherited Create(ACollection);
    FInPoint := 0;
    FOutPoint := 0;
{  finally
    if Assigned(AudioSubPanel) then
      AudioSubPanel.EndLayout;
  end; }
end;

destructor TTLAudioTrack.Destroy;
begin
  inherited Destroy;
end;

procedure TTLAudioTrack.Assign(Source: TPersistent);
begin
  if Source is TTLAudioTrack then
  begin
    if Assigned(Collection) then Collection.BeginUpdate;
    try
      InPoint   := TTLAudioTrack(Source).InPoint;
      OutPoint  := TTLAudioTrack(Source).OutPoint;
    finally
      if Assigned(Collection) then Collection.EndUpdate;
    end;
  end
  else
    inherited Assign(Source);
end;

procedure TTLAudioTrack.SetInPoint(const Value: Integer);
begin
  if FInPoint <> Value then
  begin
    FInPoint := Value;
    Changed(False);
  end;
end;

procedure TTLAudioTrack.SetOutPoint(const Value: Integer);
begin
  if FOutPoint <> Value then
  begin
    FOutPoint := Value;
    Changed(False);
  end;
end;

function TTLAudioTrack.GetAudioSubPanel: TTLAudioSubPanel;
begin
  if Assigned(Collection) and (Collection is TTLAudioTracks) then
    Result := TTLAudioTracks(Collection).AudioSubPanel
  else
    Result := nil;
end;

procedure TTLAudioTrack.SetIndex(Value: Integer);
begin
  inherited SetIndex(Value);
end;

{ TTLAudioTracks }

constructor TTLAudioTracks.Create(AAudioSubPanel: TTLAudioSubPanel; ATrackClass: TTLAudioTrackClass);
begin
  inherited Create(ATrackClass);
  FAudioSubPanel := AAudioSubPanel;
end;

function TTLAudioTracks.Add: TTLAudioTrack;
begin
  Result := TTLAudioTrack(inherited Add);
end;

function TTLAudioTracks.GetTrack(Index: Integer): TTLAudioTrack;
begin
  Result := TTLAudioTrack(inherited Items[Index]);
end;

procedure TTLAudioTracks.SetTrack(Index: Integer; Value: TTLAudioTrack);
begin
  Items[Index].Assign(Value);
end;

function TTLAudioTracks.GetOwner: TPersistent;
begin
  Result := FAudioSubPanel;
end;

procedure TTLAudioTracks.Update(Item: TCollectionItem);
//var
//  Raw: Integer;
begin
  inherited Update(Item);
  exit;

  if (FAudioSubPanel = nil) or (csLoading in FAudioSubPanel.ComponentState) then Exit;
  if Item = nil then
  begin
//    FAudioSubPanel.LayoutChanged;
  end
  else
  begin
//    Raw := FGrid.DataToRawColumn(Item.Index);
//    FAudioSubPanel.InvalidateCol(Raw);
//    FAudioSubPanel.ColWidths[Raw] := TTLAudioTrack(Item).Width;
  end;
end;

{ TTLAudioSubPanel }

constructor TTLAudioSubPanel.Create(AAudioPanel: TTLAudioPanel; AIndex: Integer);
begin
  inherited Create(AAudioPanel);
  ControlStyle := ControlStyle + [csOpaque];

  FTimeLine := AAudioPanel.TimeLine;
  FAudioPanel := AAudioPanel;
  Parent := AAudioPanel;
  FIndex := AIndex;

  Height := 72;
//  Align  := alTop;

  FTracks := TTLAudioTracks.Create(Self, TTLAudioTrack);
end;

destructor TTLAudioSubPanel.Destroy;
begin
  FTracks.Free;
  inherited Destroy;
end;

{procedure TTLAudioSubPanel.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  with Params do
  begin
//    WindowClass.style := WindowClass.style and not (CS_HREDRAW or CS_VREDRAW);
  end;
end; }

procedure TTLAudioSubPanel.SetTracks(Value: TTLAudioTracks);
begin
  Tracks.Assign(Value);
end;

procedure TTLAudioSubPanel.DrawMark(ABitmap: TBitmap);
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
    ABitmap.Canvas.Draw(L, T, Bitmap);
  finally
    Bitmap.Free;
  end;

  // Top, Bottom Line 처리
  ABitmap.Canvas.Pen.Color := clBlue;
  ABitmap.Canvas.MoveTo(L, T);
  ABitmap.Canvas.LineTo(L + W, T);
  ABitmap.Canvas.MoveTo(L, T + H);
  ABitmap.Canvas.LineTo(L + W, T + H);
end;

procedure TTLAudioSubPanel.Paint;
var
  R: TRect;
  Bitmap: TBitmap;
  I: Integer;
  Track: TTLAudioTrack;
begin
  inherited;
  Bitmap := TBitmap.Create;
  try
    with Bitmap do
    begin
      Width   := ClientWidth;
      Height  := ClientHeight;

      R := Rect(0, 0, Width, Height);

      // 전체 사각영역 프레임
      Canvas.Brush.Color := $00828C8E;
      Canvas.FrameRect(R);

      // Panel Fill Rect
      InflateRect(R, -1, -1);
      Canvas.Brush.Color := $00C2D2D4;
      Canvas.FillRect(R);

      // Mark 구간 처리
      DrawMark(Bitmap);

      // Track 처리
      for I := 0 to Tracks.Count - 1 do
      begin
        Track := Tracks[I];
        R.Left  := FTimeLine.GetXPosFromFrameNumber(Track.InPoint);
        R.Right := FTimeLine.GetXPosFromFrameNumber(Track.OutPoint);

        // Track Fill Rect
        Canvas.Brush.Color := $00D3D7BD;
        Canvas.FillRect(R);

        // Left Bar
        Canvas.Pen.Color := $00E4E6D7;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Left, R.Bottom);

        // Top Bar
        Canvas.Pen.Color := $00E4E6D7;
        Canvas.MoveTo(R.Left, R.Top);
        Canvas.LineTo(R.Right - 1, R.Top);

        // Right Bar
        Canvas.Pen.Color := $00828C8E;
        Canvas.MoveTo(R.Right - 1, R.Top);
        Canvas.LineTo(R.Right - 1, R.Bottom);
      end;
    end;
    Canvas.Draw(0, 0, Bitmap);
  finally
    Bitmap.Free;
  end;

  if Assigned(FTimeLine.FOnAudioPanelDrawEvent) then
    FTimeLine.FOnAudioPanelDrawEvent(FTimeLine, Self, FIndex);
end;

procedure TTLAudioSubPanel.DrawPanel;
begin
  inherited;
  if Assigned(FTimeLine.FOnAudioPanelDrawEvent) then
    FTimeLine.FOnAudioPanelDrawEvent(FTimeLine, Self, FIndex);
end;

procedure TTLAudioSubPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  FAudioPanel.MouseDown(Button, Shift, X, Y);
end;

procedure TTLAudioSubPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  I, InPos, OutPos: Integer;
  Track:  TTLAudioTrack;
  IsSizing: Boolean;
begin
  inherited MouseMove(Shift, X, Y);

  IsSizing := False;
  for I := 0 to Tracks.Count - 1 do
  begin
    Track := Tracks[I];
    InPos := FTimeLine.GetXPosFromFrameNumber(Track.InPoint);
    OutPos := FTimeLine.GetXPosFromFrameNumber(Track.OutPoint);

    if InRange(X, InPos - 5, InPos + 5) or InRange(X, OutPos - 5, OutPos + 5) then
    begin
      IsSizing := True;
    end;
  end;

  FSaveCursor := Screen.Cursor;
  if IsSizing then
  begin
    Screen.Cursor := crSizeWE;
    exit;
  end
  else Screen.Cursor := FSaveCursor;

  FAudioPanel.MouseMove(Shift, X, Y);
end;

procedure TTLAudioSubPanel.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FAudioPanel.MouseUp(Button, Shift, X, Y);
end;

procedure TTLAudioSubPanel.WMEraseBkgnd(var Message: TWMEraseBkgnd);
var
  DC, MemDC: HDC;
  MemBitmap, OldBitmap: HBITMAP;
  PS: TPaintStruct;
  R: TRect;
begin
{    DC := GetDC(0);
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
    end; }
  Message.Result := 1;
  exit;
{Canvas.Brush.Color := $00797979;
  R := ClientRect;
  R.Right  := R.Right - GetSystemMetrics(SM_CXVSCROLL);
  R.Bottom := R.Bottom - GetSystemMetrics(SM_CYHSCROLL);
    FrameRect(Message.DC, R, Canvas.Brush.Handle);
    R := ClientRect;
    R.Top := FAudioPanel.Top - 2;
    R.Bottom := FAudioPanel.Top;

    FillRect(Message.DC, R, Canvas.Brush.Handle);

    R := ClientRect;
    R.Bottom := FHeaderProperty.HeaderHeight;
    R.Left := FHeader.Width;

    FillRect(Message.DC, R, Canvas.Brush.Handle);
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

  with FTimeLine.AudioPanel do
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

{ TTLSplitterThread }

constructor TTLSplitterThread.Create(AOwner: TWMTimeLine);
begin
  FTimeLine := AOwner;

  FreeOnTerminate := True;
  inherited Create(True);
end;

destructor TTLSplitterThread.Destroy;
begin
  inherited Destroy;
end;

procedure TTLSplitterThread.Execute;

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
    (DoControl);
//    Delay(30);
    Sleep(30);
  end;
end;

procedure TTLSplitterThread.DoControl;
var
  P: TPoint;
  HorzSI: TScrollInfo;
  HorzVisible: Boolean;
begin
  if FTimeLine = nil then exit;

  with FTimeLine do
  begin
    if Assigned(FOnFrameNumberChangedEvent) then
    begin
//    FSplitter.Left := GetXPosFromFrameNumber(FrameNumber);
      FOnFrameNumberChangedEvent(Self, FrameNumber);
    end;
  end;
end;

{ TTLSplitter }

Procedure TTLSplitter.CreateParams( var params: TCreateParams );
begin
inherited CreateParams( params );
//params.ExStyle := params.ExStyle or WS_EX_OVERLAPPEDWINDOW;
end;

constructor TTLSplitter.Create(ATimeLine: TWMTimeLine);
begin
  inherited Create(ATimeLine);
  ControlStyle:= ControlStyle + [csOpaque];
//  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
//    csDoubleClicks, csOpaque, csReplicatable];
  FTimeLine := ATimeLine;
  Parent := ATimeLine;
//  Left := 1;
//  Height := 100;
//  Width := 1;
end;

destructor TTLSplitter.Destroy;
begin
  inherited Destroy;
end;

procedure TTLSplitter.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
  P: TPoint;

  BlendFunction: TBlendFunction;
  Bitmap: TBitmap;
begin
  inherited;
{  Bitmap := TBitmap.Create;
  Bitmap.Width := ClientWidth;
  Bitmap.Height := ClientHeight;
  Bitmap.Canvas.Brush.Color := clNavy;
  Bitmap.Canvas.FillRect(Rect(0, 0, Bitmap.Width, Bitmap.Height));
          with BlendFunction do
          begin
    BlendOp := AC_SRC_OVER;
    BlendFlags := 0;
    AlphaFormat := AC_SRC_OVER;
    SourceConstantAlpha := $3A;

          end;
//  BitBlt(Bitmap, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCINVERT);
          Alphablend(Canvas.Handle, 0, 0, ClientWidth, ClientHeight,
                     Bitmap.Canvas.Handle, 0, 0, Bitmap.Width, Bitmap.Height, BlendFunction);
  Bitmap.Free; }

  Canvas.Pen.Color := clRed;

  Canvas.Draw(0, 0, FTimeLine.HeaderProperty.RailImage.Bitmap);
  Canvas.MoveTo(FTimeLine.HeaderProperty.RailImage.Width div 2 - 1, 0);
  Canvas.LineTo(FTimeLine.HeaderProperty.RailImage.Width div 2 - 1, Height);
end;

procedure TTLSplitter.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited;
//    FControl.DrawLine;
end;

procedure TTLSplitter.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
  exit;
end;

end.
