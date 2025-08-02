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
  Controls,Math,Classes,Windows,Messages, SysUtils, Dialogs, Graphics, Forms;

const
  FrameRate23_98: Double = 23.98;
  FrameRate29_97: Double = 29.97;
  FrameRate59_94: Double = 59.94;

type
  TTLHeader = class;
  TTLHeaderProperty = class;
  TTLPanel = class;
  TTLSplitThread = class;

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


    FSplit: Integer;
    FIsSplit: Boolean;
    FIsScrolling: Boolean;

    FMouseCapture: Boolean;

    FFrameNumber: Integer;

    FMarkIn: Integer;
    FMarkOut: Integer;

    FMarkDC: HDC;
    FMarkCanvas: TCanvas;
    FMarkBitmap: TBitmap;
    FMarkBitmap1: TBitmap;
    FMarkBrush: TBrush;
    FMarkPrevBrush: HBrush;

    FScrollPos: Integer;
    FScrollMin: Integer;
    FScrollMax: Integer;
    FScrollPage: Integer;

    FVideoPanelCount: Integer;
    FVideoPanels: TList;

    function GetHeaderProperty: TTLHeaderProperty;
    procedure SetHeaderProperty(const Value: TTLHeaderProperty);
    procedure SetFrameNumber(const Value: Integer);
    procedure SetVideoPanelCount(const Value: Integer);
    function GetVideoPanel(Index: Integer): TTLPanel;
    procedure SetVideoPanel(Index: Integer; Value: TTLPanel);

    procedure CreateVideoPanels(ACount: Integer);
    procedure AdjustVideoPanels;

    procedure UpdateScrollRange;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;
  protected
    { Protected declarations }
    procedure Draw;
    procedure Paint; override;

    procedure CreateParams(var Params: TCreateParams); override;
    procedure AdjustClientRect(var Rect: TRect); override;
//    procedure WM_ERASEBKGN(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure CreateWnd; override;
    procedure DestroyWindowHandle; override;
  public
    { Public declarations }
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure DrawLinePrev;
    procedure DrawLineNext;
    procedure DrawRailPrev;
    procedure DrawRailNExt;

    procedure DrawMarkPrev;
    procedure DrawMarkNExt;

    function GetFrameNumberFromXPos(X: Integer): Integer;
    function GetXPosFromFrameNumber(F: Integer): Integer;
    procedure ZoomToFit;

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
    property Split: Integer read FSplit write FSplit;
    property IsSplit: Boolean read FIsSplit write FIsSplit default False;

    property VideoPanels[Index: Integer]: TTLPanel read GetVideoPanel write SetVideoPanel; default;
  published
    { Published declarations }
    property Align;
    property Anchors;
    property ParentFont;
//    property Color;

    property HeaderProperty: TTLHeaderProperty read FHeaderProperty write SetHeaderProperty;
    property VideoPanelCount: Integer read FVideoPanelCount write SetVideoPanelCount default 1;
  end;

  TTLHeaderProperty = class(TPersistent)
  private
    FControl: TWMTimeLine;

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

    constructor Create(AControl: TWMTimeLine);
    destructor Destroy; override;
  public
    procedure Assign(Source: TPersistent); override;
  published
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
    FControl: TWMTimeLine;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
  protected
    { Protected declarations }
    procedure DrawTime;
    procedure Paint; override;

    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(AControl: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
  published
    { Published declarations }
  end;

  TTLPanel = class(TCustomControl)
  private
    { Private declarations }
    FControl: TWMTimeLine;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
  protected
    { Protected declarations }
//    procedure DrawTime;
    procedure Paint; override;

    constructor Create(AControl: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
  published
    { Published declarations }
  end;

  TTLSplitThread = class(TThread)
  private
    { Private declarations }
    FControl: TWMTimeLine;
    FScrollTerm: Integer;
    procedure DoControl;
  protected
    procedure Execute; override;
  public
    constructor Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
    destructor Destroy; override;
  end;

  TTLSplitter = class(TCustomControl)
  private
    { Private declarations }
    FControl: TWMTimeLine;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
  protected
    { Protected declarations }
    procedure Paint; override;

//    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(AControl: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
  published
    { Published declarations }
  end;

  procedure Register;

  function FrameToTimeCode(AFrame: Integer; AFrameRate: Double): String;
  function SampleTimeToTimeCode(ASampleTime: Double; AFrameRate: Double): String;
  function TimeCodeToSampleTime(ATC: String; AFrameRate: Double): Double;

implementation

procedure Register;
begin
  RegisterComponents('Custom', [TWMTimeLine]);
end;

function FrameToTimeCode(AFrame: Integer; AFrameRate: Double): String;
const
  INIT_TIMECODE = '00:00:00:00';
var
  HH, MI, SS, FF: Integer;
  F: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  F := AFrame;

  if F <= 0 then
  begin
    Result := INIT_TIMECODE;
    exit;
  end;

  if F > 0 then F := F - 1;
  if DropFrame then
  begin
    HH := (F div (RatePerFrame * 3600));
    F  := (F mod (RatePerFrame * 3600));
    MI := (F div (RatePerFrame * 60));

    if (AFrameRate = FrameRate23_98) and ((MI mod 5) <> 0) then F := (F mod (RatePerFrame * 60)) + 1
    else if (AFrameRate = FrameRate23_98) and (AFrame <> 1) and ((MI mod 5) = 0) then F := (F mod (RatePerFrame * 60)) + 2
    else if (AFrameRate = FrameRate29_97) and ((MI mod 10) <> 0) then F := (F mod (RatePerFrame * 60)) + 2
    else if (AFrameRate = FrameRate59_94) and ((MI mod 10) <> 0) then F := (F mod (RatePerFrame * 60)) + 4
    else F := (F mod (RatePerFrame * 60));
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

  Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
end;

function SampleTimeToTimeCode(ASampleTime: Double; AFrameRate: Double): String;
var
  HH, MI, SS, FF: Integer;
  MSec: Integer;
  MilliSec: Double;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  DropFrame := (AFrameRate = FrameRate23_98) or
               (AFrameRate = FrameRate29_97) or
               (AFrameRate = FrameRate59_94);

  RatePerFrame := Round(AFrameRate);

  MilliSec := ASampleTime * 1000;
  MSec := Trunc(MilliSec);
  HH   := MSec div 3600000;
  MSec := MSec mod 3600000;
  MI   := MSec div 60000;
  MSec := MSec mod 60000;
  SS   := MSec div 1000;
  MSec := MSec mod 1000;

  FF := Trunc(MSec * AFrameRate / 1000);

  if (DropFrame) then
  begin
    if (AFrameRate = FrameRate23_98) and (FF = 0) and (SS = 0) and ((MI mod 5) <> 0) then FF := 1
    else if (AFrameRate = FrameRate23_98) and (ASampleTime <> 0) and (FF = 0) and (SS = 0) and ((MI mod 5) = 0) then FF := 2
    else if (AFrameRate = FrameRate29_97) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 2
    else if (AFrameRate = FrameRate59_94) and (FF = 0) and (SS = 0) and ((MI mod 10) <> 0) then FF := 4;
  end;

  Result := Format('%.2d:%.2d:%.2d:%.2d', [HH, MI, SS, FF]);
end;

function TimeCodeToSampleTime(ATC: String; AFrameRate: Double): Double;
var
  HH, MI, SS, FF: Integer;
  RatePerFrame: Word;
  DropFrame: Boolean;
begin
  Result := 0;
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
    end;
  except
    Result := 0;
  end;
end;

procedure TWMTimeLine.CreateWnd;
begin
  inherited;
//  AllocateLineDC;
end;

procedure TWMTimeLine.DestroyWindowHandle;
begin

//  ReleaseLineDC;
  inherited;
end;

procedure TWMTimeLine.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_HSCROLL;
//  PanelCreate(FPanelCount);
end;

procedure TWMTimeLine.AdjustClientRect(var Rect: TRect);
var
  BevelSize: Integer;
begin
  inherited AdjustClientRect(Rect);
//  InflateRect(Rect, -BorderWidth, -BorderWidth);
  BevelSize := 100;
//  if BevelOuter <> bvNone then Inc(BevelSize, BevelWidth);
//  if BevelInner <> bvNone then Inc(BevelSize, BevelWidth);
  InflateRect(Rect, -10, -100);
//  ShowMessage(IntToStr(Rect.Top));
end;

{procedure TWMTimeLine.WM_ERASEBKGN(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end; }

constructor TWMTimeLine.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
//  FA := TWinControl.Create(AOwner);
  ControlStyle := [csOpaque];

//  ControlStyle := ControlStyle - [csOpaque];
  FVideoPanels := TList.Create;
  FVideoPanelCount := 1;


  FHeaderProperty := TTLHeaderProperty.Create(Self);

  FHeader := TTLHeader.Create(Self);
  FHeader.Left := 0;
  FHeader.Top := 0;
  FHeader.Width := ClientWidth;
  FHeader.Height := 50;

  FSplit := -1;
  FIsSplit := False;

  FIsScrolling := False;

  FScrollPos := 0;

  FFrameNumber := 0;
  FMouseCapture := False;

  FSplitThread := TTLSplitThread.Create(Self, 20);

  CreateVideoPanels(FVideoPanelCount);
  AdjustVideoPanels;
end;

destructor TWMTimeLine.Destroy;
var
  I: Integer;
begin
  for I := 0 to FVideoPanels.Count - 1 do
    if Assigned(FVideoPanels[I]) then TTLPanel(FVideoPanels[I]).Free;

  FVideoPanels.Free;
  FSplitThread.Terminate;
  FHeader.Free;
  FHeaderProperty.Free;
  inherited Destroy;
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
begin
  if FFrameNumber <> Value then
    FFrameNumber := Value;
//  DrawRail;
end;

procedure TWMTimeLine.SetVideoPanelCount(const Value: Integer);
begin
  if Value <= 0 then exit;

  if FVideoPanelCount <> Value then
  begin
    CreateVideoPanels(Value);
    AdjustVideoPanels;
    FVideoPanelCount := Value;
  end;
end;

procedure TWMTimeLine.CreateVideoPanels(ACount: Integer);
var
  I: Integer;
  Panel: TTLPanel;
begin
  if ACount <= 0 then exit;

  if FVideoPanels.Count < ACount then
  begin
    for I := FVideoPanels.Count to ACount - 1 do
    begin
      Panel := TTLPanel.Create(Self);
      FVideoPanels.Add(Panel);
    end;
  end
  else if FVideoPanels.Count > ACount then
  begin
    for I := FVideoPanels.Count - 1 downto ACount do
    begin
      TTLPanel(FVideoPanels[I]).Free;
      FVideoPanels.Delete(I);
    end;
  end;
end;

function TWMTimeLine.GetVideoPanel(Index: Integer): TTLPanel;
begin
  Result := nil;
  if Index < 0 then exit;
  if Index > FVideoPanels.Count - 1 then exit;
  Result := TTLPanel(FVideoPanels[Index]);
end;

procedure TWMTimeLine.SetVideoPanel(Index: Integer; Value: TTLPanel);
begin
  VideoPanels[Index].Assign(Value);
end;

procedure TWMTimeLine.AdjustVideoPanels;
var
  I: Integer;
  Panel: TTLPanel;
  PanelTop, PanelHeight: Integer;
begin
  if FVideoPanels.Count <= 0 then exit;

  PanelHeight := (ClientHeight - FHeader.Height + FVideoPanels.Count - 1) div FVideoPanels.Count;
  PanelTop := FHeader.Height;

  for I := 0 to FVideoPanels.Count - 1 do
  begin
    Panel := FVideoPanels[I];
    Panel.Width := ClientWidth;
    Panel.Height := PanelHeight;
    Panel.Left := 0;
    Panel.Top := PanelTop + (PanelHeight * I) - I;

    Panel.Color := clBtnFace;
  end;
end;

procedure TWMTimeLine.Draw;
var
  L, T, W, H: Integer;
begin
  Canvas.Brush.Color := Self.Color;
  Canvas.FillRect(ClientRect);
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
begin
  inherited;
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
begin
  with FHeaderProperty do
  begin
    if (FHeader.ClientWidth < ((FFrameCount div FFrameSkip) * FFrameGap)) then
    begin
      FScrollMin := 0;
      FScrollMax := ((FFrameCount div FFrameSkip) * FFrameGap) - ClientWidth + 1;
    end
    else
    begin
      FScrollMin := 0;
      FScrollMax := 0;
      FScrollPos := 0;
    end;
    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);
//    EnableScrollBar(Handle, SB_HORZ, ESB_DISABLE_BOTH);
  end;
//    ShowMessage(IntToStr(FScrollMax));
end;

procedure TWMTimeLine.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  NewPos: Longint;
begin
    NewPos := FScrollPos;
    case Message.ScrollCode of
      SB_LEFT: NewPos := FScrollMin;
      SB_RIGHT: NewPos := FScrollMax;
      SB_PAGELEFT: Dec(NewPos, FHeader.ClientWidth);
      SB_PAGERIGHT: Inc(NewPos, FHeader.ClientWidth);
      SB_LINELEFT: Dec(NewPos, FHeaderProperty.FFrameStep * FHeaderProperty.FFrameGap);
      SB_LINERIGHT: Inc(NewPos, FHeaderProperty.FFrameStep * FHeaderProperty.FFrameGap);
      SB_THUMBTRACK, SB_THUMBPOSITION:
        begin
          SI.cbSize := sizeof(SI);
          SI.fMask := SIF_ALL;
          GetScrollInfo(Handle, SB_HORZ, SI);
          if SI.nTrackPos <= 1 then NewPos := FScrollMin
          else if SI.nTrackPos >= SI.nMax then NewPos := FScrollMax
          else
          begin
            NewPos := SI.nTrackPos;
          end;
        end;
    end;
    if NewPos < FScrollMin then NewPos := FScrollMin;
    if NewPos > FScrollMax then NewPos := FScrollMax;
    if FScrollPos = NewPos then exit;

//ShowMessage(IntToStr(GetFrameNumberFromXPos(FHeader.ClientWidth)));
//  FScrollPos
//  Pos := GetScrollPos(Handle, SB_HORZ);
//    DrawMarkPrev;
    if FSplitThread.Suspended then DrawLinePrev;
    DrawRailPrev;

    FScrollPos := NewPos;

    SetScrollPos(Handle, SB_HORZ, FScrollPos, True);
//    FIsSplit := True;
//    DrawRailPrev;
//    Draw;
    FHeader.DrawTime;
//DrawMarkNext;////    FHeader.Paint;
    DrawRailNExt;
    if FSplitThread.Suspended then DrawLineNext;
//    Paint;//Invalidate;
//    Paint;//Invalidate;
//    Paint;//Invalidate;
//    FIsSplit := False;
end;

procedure TWMTimeLine.WMSize(var Msg: TWMSize);
var
  A: Integer;
begin
  inherited;
  FHeader.Width := Msg.Width;
  UpdateScrollRange;
  AdjustVideoPanels;
//  if UseRightToLeftAlignment then Invalidate;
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
    FBrush.Color := cl3DDkShadow;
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
begin
    P.Y := 0;
    P.X := FSplit;// else
  BitBlt(FLineDC, P.X, P.Y, 1, FHeader.Height, FLineBitmap.Canvas.Handle, 0, 0, SRCCOPY);
end;

procedure TWMTimeLine.DrawLineNext;
var
  P: TPoint;
begin
    P.Y := 0;
    P.X := FSplit;// else
  FLineBitmap.Width := 1;
  FLineBitmap.Height := FHeader.Height;
  BitBlt(FLineBitmap.Canvas.HAndle,0, 0, FLineBitmap.Width, FLineBitmap.Height, Canvas.Handle, P.X, P.Y, SRCCOPY);
  with P do PatBlt(FLineDC, X, Y, 1, FHeader.Height, PATCOPY);
end;

procedure TWMTimeLine.DrawRailPrev;
var
  P: TPoint;
  X, iPos: Integer;
begin
    P.Y := FHeader.Height;
    P.X := GetXPosFromFrameNumber(FFrameNumber);
//    P.Y := Top + 2;
  with FHeaderProperty do
  begin
//  BitBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, SRCERASE);
  BitBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  StretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCERASE);
//  StretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailBitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);

//  BitBlt(FSplitDC, P.X, P.Y, 1, Height - P.Y, FSplitBitmap.Canvas.Handle, 0, 0, SRCERASE);
  BitBlt(FSplitDC, P.X, P.Y, 1, Height - P.Y, FSplitBitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, SRCERASE);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
end;

procedure TWMTimeLine.DrawRailNext;
var
  P: TPoint;
  X, iPos: Integer;
begin
    P.Y := FHeader.Height;
    P.X := GetXPosFromFrameNumber(FFrameNumber);
//    P.Y := Top + 2;
  with FHeaderProperty do
  begin
  FRailBitmap.Width := FHeaderProperty.FRailImage.Width;
  FRailBitmap.Height := FHeaderProperty.FRailImage.Height;
  BitBlt(FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, SRCCOPY);
  BitBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
//  StretchBlt(FRailBitmap.Canvas.HAndle,0, 0, FRailImage.Width, FRailImage.Height, Canvas.Handle, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, SRCCOPY);
//  StretchBlt(FSplitDC, P.X - (FRailImage.Width div 2), P.Y - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);

  FSplitBitmap.Width := 1;
  FSplitBitmap.Height := Height - P.Y;
  BitBlt(FSplitBitmap.Canvas.Handle,0, 0, 1, Height - P.Y, Canvas.Handle, P.X, P.Y, SRCCOPY);
//  MoveToEx(FSplitDC, P.X, P.Y, @P);
//  LineTo(FSplitDC, P.X, P.Y + Height);
  with P do PatBlt(FSplitDC, X, Y, 1, Height - P.Y, PATCOPY);
//  BitBlt(FSplitDC, P.X, P.Y, 1, Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, SRCCOPY);
  end;
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATCOPY);
//  with P do PatBlt(FSplitDC, X, Y, 1, Height, PATINVERT);
end;

procedure TWMTimeLine.DrawMarkPrev;
var
  P: TPoint;
  X, Y: Integer;
  L, T, W, H: Integer;
begin
  FMarkIn := 0;
  FMarkOut := 100;
  L := GetXPosFromFrameNumber(FMarkIn);
  if L < 0 then L := 0;
  W := GetXPosFromFrameNumber(FMarkOut) - L;
  T := 0;
  H := ClientHeight;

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
  FMarkIn := 0;
  FMarkOut := 100;
  L := GetXPosFromFrameNumber(FMarkIn);
  if L < 0 then L := 0;
  W := GetXPosFromFrameNumber(FMarkOut) - L;
  T := 0;
  H := ClientHeight;


  FMarkBitmap.Width := W;
  FMarkBitmap.Height := H;
  BitBlt(FMarkBitmap.Canvas.Handle, 0, 0, W, H, Canvas.Handle, L, T, SRCCOPY);

  Bitmap := TBitmap.Create;
  Bitmap.Width := W;
  Bitmap.Height := H;
  Bitmap.Canvas.Brush.Color := clNavy;
  Bitmap.Canvas.FillRect(Rect(L, T, W, H));
          with BlendFunction do
          begin
    BlendOp := AC_SRC_OVER;
    BlendFlags := 0;
    AlphaFormat := 0;
    SourceConstantAlpha := $3A;

          end;
//  BitBlt(Bitmap, L, T, W, H, FMarkBitmap.Canvas.Handle, 0, 0, SRCINVERT);
          Alphablend(FMarkDC, L, T, W, H,
                     Bitmap.Canvas.Handle, 0, 0, Bitmap.Width, FMarkBitmap.Height, BlendFunction);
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
    with FHeaderProperty do
      Result := Trunc((X + FScrollPos) / (FrameGap / FrameSkip));

    if (Result < 0) then Result := 0;
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
//  if F <= 0 then Result := 0
//  else
    with FHeaderProperty do
      Result := Trunc(F * (FrameGap / FrameSkip)) - FScrollPos;

    if (F >= FHeaderProperty.FFrameCount) and (Result >= ClientWidth) then Result := ClientWidth - 1;
end;

procedure TWMTimeLine.ZoomToFit;
begin
  with FHeaderProperty do
  begin
    FFrameGap := 7;
    FFrameStep := 15;
    FFrameSkip := (FFrameCount * FFrameGap) div (ClientWidth - 2);
    if FFrameSkip <= 0 then FFrameSkip := 1;
    UpdateScrollRange;
//    Invalidate;
  end;
//  ShowMessage(IntToStr(GetFrameNumberFromXPos(ClientWidth - 1)));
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

procedure TWMTimeLine.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  I: Integer;
  SplitPos: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    SplitPos := GetXPosFromFrameNumber(FFrameNumber);

    if InRange(X, SplitPos - 5, SplitPos + 5) then
    begin
      FMouseCapture := True;

      DrawLinePrev;
{      FControl.DrawRailPrev;
      FControl.FFrameNumber := FControl.GetFrameNumberFromXPos(X);
  //    Paint;
      FControl.DrawRailNext; }
    end;

//    FMouseCapture := True;
//  AllocateLineDC;
//      DrawLine;
  end;
end;

procedure TWMTimeLine.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewSplit: Integer;
  NewSize, Split: Integer;
  SplitPos: Integer;
begin
  inherited MouseMove(Shift, X, Y);
    if not FIsSplit then  exit;
//  if csLoading in ComponentState then exit;

  if FMouseCapture and not (ssLeft in Shift) then
  begin
    DrawLineNext;
    FMouseCapture := False;
  end;

  if FMouseCapture and (ssLeft in Shift) then
  begin
    Screen.Cursor := crHSplit;
      DrawRailPrev;
      FFrameNumber := GetFrameNumberFromXPos(X);
//      if (FFrameNumber <= 1) then FFrameNumber := 1;
//      RePaint;
      GetParentForm(Self).Caption := Format('%d', [FFrameNumber]);
      DrawRailNext;
  end
  else
  begin
  SplitPos := GetXPosFromFrameNumber(FFrameNumber);

  if InRange(X, SplitPos - 5, SplitPos + 5) then
    Screen.Cursor := crHSplit
  else Screen.Cursor := crDefault;
  end;

  NewSplit := X;
//  DrawLine;
  if not FMouseCapture then DrawLinePrev;
  FSplit := NewSplit;
//  DrawLine;
  if not FMouseCapture then DrawLineNext;

  if FMouseCapture then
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
//  if Assigned(FControl) then
  if Button = mbLeft then
  begin
    if FMouseCapture then
    DrawLineNext;
    FMouseCapture := False;
      GetParentForm(Self).Caption := Format('%d, %d', [X, Y]);
//    UpdateControlSize;
//    StopSizing;
//    ReleaseLineDC;
    if Assigned(FSplitThread) and not (FSplitThread.Suspended) then FSplitThread.Suspend;
  end;
  Screen.Cursor := crDefault;
end;

{ TTLHeaderProperty}

constructor TTLHeaderProperty.Create(AControl: TWMTimeLine);
begin
  FControl := AControl;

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

procedure TTLHeaderProperty.SetFrameCount(Value: Integer);
begin
  if FFrameCount <> Value then
  begin
    FFrameCount := Value;
    FControl.UpdateScrollRange;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameRate(Value: Double);
begin
  if FFrameRate <> Value then
  begin
    FFrameRate := Value;
    FControl.FHeader.Repaint;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameStep(Value: Integer);
begin
  if FFrameStep  <> Value then
  begin
    FFrameStep  := Value;
    FControl.FHeader.Repaint;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameGap(Value: Integer);
begin
  if FFrameGap  <> Value then
  begin
    FFrameGap  := Value;
    FControl.UpdateScrollRange;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameSkip(Value: Integer);
begin
  if FFrameSkip  <> Value then
  begin
    FFrameSkip  := Value;
    FControl.UpdateScrollRange;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarGap(Value: Integer);
begin
  if FBarGap  <> Value then
  begin
    FBarGap  := Value;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarLarge(Value: Integer);
begin
  if FBarLarge  <> Value then
  begin
    FBarLarge  := Value;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarSmall(Value: Integer);
begin
  if FBarSmall  <> Value then
  begin
    FBarSmall  := Value;
    FControl.FHeader.Repaint;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
    FBarColor := Value;
    FControl.FHeader.Repaint;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    FControl.FHeader.Repaint;
//    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetRailImage(Value: TPicture);
begin
  FRailImage.Assign(Value);
//  FControl.Invalidate;
end;

{ TTLHeader }

procedure TTLHeader.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
end;

constructor TTLHeader.Create(AControl: TWMTimeLine);
begin
  inherited Create(AControl);
{  TControlStyle = set of (csAcceptsControls, csCaptureMouse,
    csDesignInteractive, csClickEvents, csFramed, csSetCaption, csOpaque,
    csDoubleClicks, csFixedWidth, csFixedHeight, csNoDesignVisible,
    csReplicatable, csNoStdEvents, csDisplayDragImage, csReflector,
    csActionClient, csMenuEvents, csNeedsBorderPaint, csParentBackground); }


//  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
//    csDoubleClicks, csOpaque, csReplicatable];
  FControl := AControl;
  Parent := AControl;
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
  L, T, W, H: Integer;

begin
  inherited;

//  FScrollPos

  with FControl.HeaderProperty do
  begin
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);

  FControl.FMarkIn := 0;
  FControl.FMarkOut := 100;
  L := FControl.GetXPosFromFrameNumber(FControl.FMarkIn);
  if L < 0 then L := 0;
  W := FControl.GetXPosFromFrameNumber(FControl.FMarkOut) - L;
  T := 0;
  H := ClientHeight;

    Canvas.Brush.Color := $00BBAEA9;
  Canvas.FillRect(Rect(L, T, W, H));

    Canvas.Pen.Color := BarColor;

    Canvas.Font := FControl.Font;

    iPos := 0;
    I := FControl.GetFrameNumberFromXPos(0);

//    FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;
//    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);


    while (iPos <= ClientWidth) do
  //  for I := 0 to FFrameCount - 1 do
    begin
      iPos := (I div FrameSkip) * FrameGap - FControl.FScrollPos;
      if {(I = FrameCount) or} (((I div FrameSkip) mod FrameStep) = 0) then
      begin
        TC := FrameToTimeCode(I + 1, FrameRate);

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
      Inc(I, FrameSkip);
    end;

//    iPos := 0;
//    iPos := FControl.GetXPosFromFrameNumber(FControl.FFrameNumber);
//    Canvas.Draw(iPos - (FRailImage.Width div 2), Height - FRailImage.Height, FRailImage.Graphic);
//    StretchBlt(FControl.FSplitDC, iPos - (FRailImage.Height div 2), Height - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);
  end;
end;

procedure TTLHeader.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
  P: TPoint;

begin
  inherited;

//  FScrollPos
           DrawTime;
  if not (csDesigning in ComponentState) then
  begin
//  FControl.DrawMarkNext;
//  FControl.DrawRailPrev;
//  GetCursorPos(P);
//  P := ScreenToClient(P);
//  FControl.FFrameNumber := FControl.GetFrameNumberFromXPos(P.X);

  FControl.DrawRailNext;
  if not FControl.FIsSplit then
  begin
  FControl.DrawLinePrev;
  GetCursorPos(P);
  P := ScreenToClient(P);
  FControl.FSplit := P.X;
  FControl.DrawLineNext;
  end
  else
  begin
    if not FControl.FMouseCapture then
    begin
      FControl.DrawLineNext;
    end;

{    if FControl.FMouseCapture then
    begin
      GetCursorPos(P);
      P := ScreenToClient(P);
      if not (InRange(P.X, 0, ClientWidth)) or not (InRange(P.Y, 0, ClientHeight)) then
      FControl.DrawLine;
    end; }
//    FControl.DrawLine;
  end;
  FControl.FIsSplit := True;
  end;
  exit;


end;

procedure TTLHeader.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  I: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    FControl.FMouseCapture := True;

    FControl.DrawLinePrev;
    FControl.DrawRailPrev;
    FControl.FFrameNumber := FControl.GetFrameNumberFromXPos(X);
//    Paint;
    FControl.DrawRailNext;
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
    if not FControl.FIsSplit then  exit;
  with FControl do
  begin
  if FMouseCapture and not (ssLeft in Shift) then
  begin
    DrawLineNext;
    FMouseCapture := False;
  end;

    if (ssLeft in Shift) and FMouseCapture then
    begin
    if Assigned(FSplitThread) then FSplitThread.Resume;
      FControl.DrawRailPrev;
      FControl.FFrameNumber := FControl.GetFrameNumberFromXPos(X);
//      RePaint;
      FControl.DrawRailNext;
      NewSplit := GetXPosFromFrameNumber(GetFrameNumberFromXPos(X));
    FSplit := NewSplit;
    end
    else
    begin
    Screen.Cursor := crDefault;
    F := GetFrameNumberFromXPos(X);
    with HeaderProperty do
    begin
      NewSplit := GetXPosFromFrameNumber(GetFrameNumberFromXPos(X));
    end;
    DrawLinePrev;

    FSplit := NewSplit;
    GetParentForm(Self).Caption := IntToStr(F);
     DrawLineNext;
//    DrawLine;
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
    if FControl.FMouseCapture then FControl.DrawLineNext;
//    UpdateControlSize;
//    StopSizing;
//    ReleaseLineDC;
    FControl.FMouseCapture := False;
    if Assigned(FControl.FSplitThread) then FControl.FSplitThread.Suspend;
  end;
end;

{ TTLPanel }

constructor TTLPanel.Create(AControl: TWMTimeLine);
begin
  inherited Create(AControl);
  ControlStyle := [csOpaque, csAcceptsControls];

  FControl := AControl;
  Parent := AControl;
end;

destructor TTLPanel.Destroy;
begin
  inherited Destroy;
end;

procedure TTLPanel.Paint;
begin
  inherited;
  Canvas.Brush.Color := clBtnFace;
  Canvas.Pen.Color := clGray;
{  Canvas.MoveTo(0, 0);
  Canvas.LineTo(ClientWidth - 1, 0);
  Canvas.MoveTo(0, 0);
  Canvas.LineTo(0, ClientHeight - 1);
  Canvas.MoveTo(ClientWidth - 1, 0);
  Canvas.LineTo(ClientWidth - 1, ClientHeight - 1); }

  Canvas.Rectangle(ClientRect);
end;

procedure TTLPanel.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseDown(Button, Shift, X, Y);
  FControl.MouseDown(Button, Shift, X, Y);
end;

procedure TTLPanel.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited MouseMove(Shift, X, Y);
  FControl.MouseMove(Shift, X, Y);
end;

procedure TTLPanel.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited MouseUp(Button, Shift, X, Y);
  FControl.MouseUp(Button, Shift, X, Y);
end;

{ TTLSplitThread }

constructor TTLSplitThread.Create(AOwner: TWMTimeLine; AScrollTerm: Integer);
begin
  FControl := AOwner;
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
  if FControl = nil then exit;

  with FControl do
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

    if P.X < 0 then Perform(WM_HSCROLL, SB_LINELEFT, 0)
    else if P.X > Width then Perform(WM_HSCROLL, SB_LINERIGHT, 0);
  end;
end;

{ TTLSplitter }

constructor TTLSplitter.Create(AControl: TWMTimeLine);
begin
  inherited Create(AControl);
  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
    csDoubleClicks, csOpaque, csReplicatable];
  FControl := AControl;
  Parent := AControl;
  Width := 10;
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

begin
  inherited;
  with FControl.FHeaderProperty do
  begin
    iPos := FControl.GetXPosFromFrameNumber(FControl.FFrameNumber);
    Canvas.Draw((iPos - FRailImage.Width) div 2, 0, FRailImage.Graphic);

    Canvas.Pen.Color := clRed;
    Canvas.MoveTo(iPos, FControl.FHeader.Height);
    Canvas.LineTo(iPos, FControl.Height);
  end;
end;

procedure TTLSplitter.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited;
//    FControl.DrawLine;
end;

end.
