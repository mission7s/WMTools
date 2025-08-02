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

  TTLSplitter = class;

  TWMTimeLine = class(TCustomControl)
  private
    { Private declarations }
    FTLHeader: TTLHeader;
    FTLHeaderProperty: TTLHeaderProperty;
    FTLSplitter: TTLSplitter;

    FLineDC: HDC;
    FBrush: TBrush;
    FPrevBrush: HBrush;

    FRailDC: HDC;

    FSplit: Integer;
    FIsSplit: Boolean;
    FIsScrolling: Boolean;

    FFrameNumber: Integer;

    FScrollPos: Integer;
    FScrollMin: Integer;
    FScrollMax: Integer;
    FScrollPage: Integer;

    function GetHeaderProperty: TTLHeaderProperty;
    procedure SetHeaderProperty(const Value: TTLHeaderProperty);
    procedure SetFrameNumber(const Value: Integer);

    procedure UpdateScrollRange;

    procedure WMHScroll(var Message: TWMHScroll); message WM_HSCROLL;
    procedure WMSize(var Msg: TWMSize); message WM_SIZE;

    procedure AllocateLineDC;
    procedure ReleaseLineDC;

    procedure WMCreate(var Message: TWMCreate); message WM_CREATE;
    procedure WMDestroy(var Message: TWMDestroy); message WM_DESTROY;
  protected
    { Protected declarations }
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
    procedure DrawLine;
    procedure DrawRail;

    function GetFrameNumberFromXPos(X: Integer): Integer;
    function GetXPosFromFrameNumber(F: Integer): Integer;
    procedure ZoomToFit;

    property FrameNumber: Integer read FFrameNumber write SetFrameNumber;
    property Split: Integer read FSplit write FSplit;
    property IsSplit: Boolean read FIsSplit write FIsSplit default False;
  published
    { Published declarations }
    property Align;
    property Anchors;
    property ParentFont;

    property HeaderProperty: TTLHeaderProperty read FTLHeaderProperty write SetHeaderProperty;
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
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
  protected
    { Protected declarations }
    procedure Paint; override;

    procedure CreateParams(var Params: TCreateParams); override;
    constructor Create(AControl: TWMTimeLine);
    destructor Destroy; override;
  public
    { Public declarations }
  published
    { Published declarations }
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
//  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
//    csSetCaption, csOpaque, csDoubleClicks, csReplicatable];

//  ControlStyle := ControlStyle - [csOpaque];

  FTLHeaderProperty := TTLHeaderProperty.Create(Self);

  FTLHeader := TTLHeader.Create(Self);
  FTLSplitter := TTLSplitter.Create(Self);
  FTLHeader.Left := 0;
  FTLHeader.Top := 0;
  FTLHeader.Width := ClientWidth;
  FTLHeader.Height := 50;

  FSplit := -1;
  FIsSplit := False;

  FIsScrolling := False;

  FScrollPos := 0;

  FFrameNumber := 0;
end;

destructor TWMTimeLine.Destroy;
begin
  FTLHeader.Free;
  FTLHeaderProperty.Free;
  inherited Destroy;
end;

function TWMTimeLine.GetHeaderProperty: TTLHeaderProperty;
begin
  Result := FTLHeaderProperty;
end;

procedure TWMTimeLine.SetHeaderProperty(const Value: TTLHeaderProperty);
begin
  FTLHeaderProperty.Assign(Value);
end;

procedure TWMTimeLine.SetFrameNumber(const Value: Integer);
begin
  FFrameNumber := Value;
end;

procedure TWMTimeLine.Paint;
var
  I: Integer;
  iLine, iStep, iPos, iLength: Integer;
  TC: String;
begin
  inherited;
  with FTLHeaderProperty do
  begin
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

    if not FIsSplit then
    begin
      DrawLine;
//      FIsSplit := False;
    end;
  end;
end;

procedure TWMTimeLine.UpdateScrollRange;
var
  Pos, Min, Max: Integer;
begin
  with FTLHeaderProperty do
  begin
    if (FTLHeader.ClientWidth < ((FFrameCount div FFrameSkip) * FFrameGap)) then
    begin
      FScrollMin := 0;
      FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;
    end
    else
    begin
      FScrollMin := 0;
      FScrollMax := 0;
      FScrollPos := 0;
    end;
    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);
  end;
end;

procedure TWMTimeLine.WMHScroll(var Message: TWMHScroll);
var
//  Key: TDBCtrlGridKey;
  SI: TScrollInfo;
  NewPos: Longint;
begin
//ShowMessage(IntToStr(GetFrameNumberFromXPos(FTLHeader.ClientWidth)));
//  FScrollPos
//  Pos := GetScrollPos(Handle, SB_HORZ);
    NewPos := FScrollPos;
    case Message.ScrollCode of
      SB_LEFT: NewPos := FScrollMin;
      SB_RIGHT: NewPos := FScrollMax;
      SB_PAGELEFT: Dec(NewPos, FTLHeader.ClientWidth);
      SB_PAGERIGHT: Inc(NewPos, FTLHeader.ClientWidth);
      SB_LINELEFT: Dec(NewPos, FTLHeaderProperty.FFrameStep * FTLHeaderProperty.FFrameGap);
      SB_LINERIGHT: Inc(NewPos, FTLHeaderProperty.FFrameStep * FTLHeaderProperty.FFrameGap);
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
    FScrollPos := NewPos;

    SetScrollPos(Handle, SB_HORZ, FScrollPos, True);
//    FIsSplit := True;
    FTLHeader.Repaint;//Invalidate;
    FTLHeader.Repaint;//Invalidate;
//    FIsSplit := False;
end;

procedure TWMTimeLine.WMSize(var Msg: TWMSize);
var
  A: Integer;
begin
  inherited;
  FTLHeader.Width := Msg.Width;
  FTLSplitter.Height := Msg.Height;
  UpdateScrollRange;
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
    FBrush.Color := clGray;
//{$ENDIF}
  end;
  FPrevBrush := SelectObject(FLineDC, FBrush.Handle);

  FRailDC := GetDCEx(Handle, 0, DCX_CACHE or DCX_CLIPSIBLINGS);
end;

procedure TWMTimeLine.DrawLine;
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
  with P do PatBlt(FLineDC, X, Y, 1, Height, PATINVERT);
//    StretchBlt(FRailDC, P.X, FTLHeader.Height - FTLHeaderProperty.FRailImage.Height, FTLHeaderProperty.FRailImage.Width, FTLHeaderProperty.FRailImage.Height, FTLHeaderProperty.FRailImage.Bitmap.Canvas.Handle, 0, 0, FTLHeaderProperty.FRailImage.Width, FTLHeaderProperty.FRailImage.Height, SRCERASE);
  finally
//  ReleaseLineDC;
  end;
end;

procedure TWMTimeLine.DrawRail;
var
  P: TPoint;
  X: Integer;
begin
//  X := Get

//  FFrameNumber :=
//  AllocateLineDC;
  try
//  ReleaseLineDC;
//  FLineVisible := not FLineVisible;
//  P := Point(Left, Top);
//  if Align in [alLeft, alRight] then
    P.Y := 0;
    P.X := FSplit;// else
//    P.Y := Top + 2;
  with P do PatBlt(FLineDC, X, Y, 1, Height, PATINVERT);
  finally
//  ReleaseLineDC;
  end;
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

  ReleaseDC(Handle, FRailDC);
end;

function TWMTimeLine.GetFrameNumberFromXPos(X: Integer): Integer;
begin
  with FTLHeaderProperty do
    Result := Trunc(X / (FrameGap / FrameSkip));
end;

function TWMTimeLine.GetXPosFromFrameNumber(F: Integer): Integer;
begin
  with FTLHeaderProperty do
    Result := Trunc(F * (FrameGap / FrameSkip));// - FScrollPos;
end;

procedure TWMTimeLine.ZoomToFit;
begin
  with FTLHeaderProperty do
  begin
    FFrameGap := 7;
    FFrameStep := 15;
    FFrameSkip := (FFrameCount div ClientWidth) * (FFrameGap);
    UpdateScrollRange;
    Invalidate;
  end;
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
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
//  AllocateLineDC;
//      DrawLine;
  end;
end;

procedure TWMTimeLine.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewSize, Split: Integer;
begin
  inherited;
    if not FIsSplit then  exit;
//  if csLoading in ComponentState then exit;
      GetParentForm(Self).Caption := Format('%d, %d', [X, Y]);

//  if (ssLeft in Shift) then
  begin
//    if FIsSplit >= 0 then FSplit := FIsSplit;
//    if FSplit >= 0 then DrawLine;
//    if FSplit < 0 then FSplit := X;
    DrawLine;
    FSplit := X;
//    GetParentForm(Self).Caption := IntToStr(1);
     DrawLine;
//    DrawLine;
  end;
//  ReleaseLineDC;
end;

procedure TWMTimeLine.MouseUp(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
//  if Assigned(FControl) then
  begin
//    DrawLine;
//    UpdateControlSize;
//    StopSizing;
//    ReleaseLineDC;
  end;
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
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameRate(Value: Double);
begin
  if FFrameRate <> Value then
  begin
    FFrameRate := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameStep(Value: Integer);
begin
  if FFrameStep  <> Value then
  begin
    FFrameStep  := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameGap(Value: Integer);
begin
  if FFrameGap  <> Value then
  begin
    FFrameGap  := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetFrameSkip(Value: Integer);
begin
  if FFrameSkip  <> Value then
  begin
    FFrameSkip  := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarGap(Value: Integer);
begin
  if FBarGap  <> Value then
  begin
    FBarGap  := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarLarge(Value: Integer);
begin
  if FBarLarge  <> Value then
  begin
    FBarLarge  := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarSmall(Value: Integer);
begin
  if FBarSmall  <> Value then
  begin
    FBarSmall  := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetBarColor(Value: TColor);
begin
  if FBarColor <> Value then
  begin
    FBarColor := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetColor(Value: TColor);
begin
  if FColor <> Value then
  begin
    FColor := Value;
    FControl.Invalidate;
  end;
end;

procedure TTLHeaderProperty.SetRailImage(Value: TPicture);
begin
  FRailImage.Assign(Value);
  FControl.Invalidate;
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


  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
    csDoubleClicks, csOpaque, csReplicatable];
  FControl := AControl;
  Parent := AControl;
//  inherited Create(AOwner);
//  FControl := AControl;

//  ControlStyle := [csAcceptsControls, csCaptureMouse, csClickEvents,
//    csSetCaption, csOpaque, csDoubleClicks, csReplicatable];

//  ControlStyle := ControlStyle + [csNoStdEvents	];
end;

destructor TTLHeader.Destroy;
begin
  inherited Destroy;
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

  with FControl.HeaderProperty do
  begin
    Canvas.Brush.Color := Color;
    Canvas.FillRect(ClientRect);

    Canvas.Pen.Color := BarColor;

    Canvas.Font := FControl.Font;

    iPos := 0;
    I := FControl.GetFrameNumberFromXPos(FControl.FScrollPos);

//    FScrollMax := (FFrameCount div FFrameSkip) * FFrameGap;
//    SetScrollRange(Handle, SB_HORZ, FScrollMin, FScrollMax, True);


    while (iPos <= ClientWidth) do
  //  for I := 0 to FFrameCount - 1 do
    begin
      iPos := (I div FrameSkip) * FrameGap - FControl.FScrollPos;
      if (I = FrameCount) or (((I div FrameSkip) mod FrameStep) = 0) then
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
//    iPos := FControl.GetXPosFromFrameNumber(FControl.FFrameNumber) + FControl.FScrollPos;
//    StretchBlt(FControl.FRailDC, iPos, Height - FRailImage.Height, FRailImage.Width, FRailImage.Height, FRailImage.Bitmap.Canvas.Handle, 0, 0, FRailImage.Width, FRailImage.Height, SRCCOPY);
  end;
  if not FControl.FIsSplit then
  begin
  FControl.DrawLine;
  GetCursorPos(P);
  P := ScreenToClient(P);
  FControl.FSplit := P.X;
  FControl.DrawLine;
  end
  else   FControl.DrawLine;

  FControl.FIsSplit := True;
  exit;


end;

procedure TTLHeader.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  NewSplit: Integer;
  F: Integer;
begin
  inherited;
    if not FControl.FIsSplit then  exit;
  with FControl do
  begin
    F := GetFrameNumberFromXPos(X + FScrollPos);
    with HeaderProperty do
    begin
      NewSplit := GetXPosFromFrameNumber(GetFrameNumberFromXPos(X + FScrollPos)) - FScrollPos;
    end;
    DrawLine;
    FSplit := NewSplit;
    GetParentForm(Self).Caption := IntToStr(F);
     DrawLine;
//    DrawLine;
  end;
//  ReleaseLineDC;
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
  with FControl.FTLHeaderProperty do
  begin
    iPos := FControl.GetXPosFromFrameNumber(FControl.FFrameNumber) + FControl.FScrollPos;
    Canvas.Draw((iPos - FRailImage.Width) div 2, 0, FRailImage.Graphic);

    Canvas.Pen.Color := clRed;
    Canvas.MoveTo(iPos, FControl.FTLHeader.Height);
    Canvas.LineTo(iPos, FControl.Height);
  end;
end;

procedure TTLSplitter.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  inherited;
    FControl.DrawLine;
end;

end.
